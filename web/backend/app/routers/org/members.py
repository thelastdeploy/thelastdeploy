# web/backend/app/routers/org/members.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core import (
    get_current_organization,
    get_current_user,
    get_db,
    require_any_permission,
    require_permission,
)
from app.models import Organization, OrganizationMembership, Permission, Role, RolePermission, User
from app.schemas import (
    MemberBulkRemoveRequest,
    MemberRoleBatchUpdateRequest,
    MemberRoleUpdateRequest,
    MessageResponse,
    OrganizationMemberResponse,
)
from app.services.audit import log_audit_event
from app.services.org.roles import count_active_roles_manage_holders

router = APIRouter()


@router.get("/{org_slug}/members", response_model=list[OrganizationMemberResponse])
async def list_organization_members(
    org_slug: str,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("members.view", "members.manage", "roles.assign", "cohorts.manage", "analytics.view")),
):
    """List members of the organization (requires member, role, cohort, or analytics management/view permission)."""
    organization, _ = org_and_mem
    stmt = (
        select(OrganizationMembership)
        .options(
            selectinload(OrganizationMembership.user),
            selectinload(OrganizationMembership.role),
        )
        .where(
            OrganizationMembership.organization_id == organization.id,
            OrganizationMembership.status != "removed",
        )
        .order_by(OrganizationMembership.joined_at.asc())
    )
    memberships = (await db.execute(stmt)).scalars().all()

    return [
        OrganizationMemberResponse(
            membership_id=m.id,
            user_id=m.user.id,
            username=m.user.username,
            email=m.user.email,
            status=m.status,
            roles=[m.role.slug] if m.role else [],
            total_xp=m.total_xp,
            unverified_xp=m.unverified_xp,
            joined_at=m.joined_at,
        )
        for m in memberships
    ]


@router.patch("/{org_slug}/members/{user_id}/role", response_model=OrganizationMemberResponse)
async def update_member_role(
    org_slug: str,
    user_id: int,
    body: MemberRoleUpdateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("roles.assign", "members.manage")),
):
    """Change the role of an organization member (requires 'members.manage' permission)."""
    organization, _ = org_and_mem
    stmt = (
        select(OrganizationMembership)
        .options(
            selectinload(OrganizationMembership.user),
            selectinload(OrganizationMembership.role),
        )
        .where(
            OrganizationMembership.organization_id == organization.id,
            OrganizationMembership.user_id == user_id,
            OrganizationMembership.status != "removed",
        )
    )
    target_mem = (await db.execute(stmt)).scalar_one_or_none()
    if not target_mem:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Member not found in organization.",
        )

    clean_role_slug = body.role.strip().lower()
    target_role = await db.scalar(
        select(Role).where(Role.organization_id == organization.id, Role.slug == clean_role_slug)
    )
    if not target_role:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Role '{body.role}' is not recognized.",
        )

    target_had_roles_manage = (
        await db.scalar(
            select(RolePermission.id)
            .join(Permission, Permission.id == RolePermission.permission_id)
            .where(RolePermission.role_id == target_mem.role_id, Permission.key == "roles.manage")
            .limit(1)
        )
        is not None
    )

    target_has_roles_manage = (
        await db.scalar(
            select(RolePermission.id)
            .join(Permission, Permission.id == RolePermission.permission_id)
            .where(RolePermission.role_id == target_role.id, Permission.key == "roles.manage")
            .limit(1)
        )
        is not None
    )

    if target_had_roles_manage and not target_has_roles_manage:
        other_holders = await count_active_roles_manage_holders(
            db, organization.id, exclude_membership_id=target_mem.id
        )
        if other_holders == 0:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot remove 'roles.manage' from the last member holding it in this organization.",
            )

    target_mem.role_id = target_role.id
    await db.commit()
    await db.refresh(target_mem)

    await log_audit_event(
        db,
        action="member.role_updated",
        entity_type="membership",
        entity_id=str(target_mem.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"user_id": user_id, "new_role": target_role.slug},
    )

    return OrganizationMemberResponse(
        membership_id=target_mem.id,
        user_id=target_mem.user.id,
        username=target_mem.user.username,
        email=target_mem.user.email,
        status=target_mem.status,
        roles=[target_role.slug],
        total_xp=target_mem.total_xp,
        unverified_xp=target_mem.unverified_xp,
        joined_at=target_mem.joined_at,
    )


@router.delete("/{org_slug}/members/{user_id}", response_model=MessageResponse)
async def remove_organization_member(
    org_slug: str,
    user_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("members.manage")),
):
    """Remove a member from the organization (requires 'members.manage' permission)."""
    organization, _ = org_and_mem
    if current_user.id == user_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You cannot remove yourself from the organization.",
        )

    stmt = select(OrganizationMembership).where(
        OrganizationMembership.organization_id == organization.id,
        OrganizationMembership.user_id == user_id,
        OrganizationMembership.status != "removed",
    )
    target_mem = await db.scalar(stmt)
    if not target_mem:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Member not found in organization.",
        )

    target_has_roles_manage = (
        await db.scalar(
            select(RolePermission.id)
            .join(Permission, Permission.id == RolePermission.permission_id)
            .where(
                RolePermission.role_id == target_mem.role_id,
                Permission.key == "roles.manage",
            )
            .limit(1)
        )
        is not None
    )
    if target_has_roles_manage:
        other_holders = await count_active_roles_manage_holders(
            db, organization.id, exclude_membership_id=target_mem.id
        )
        if other_holders == 0:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot remove the last member holding 'roles.manage' in this organization.",
            )

    target_mem.status = "removed"
    db.add(target_mem)
    await db.commit()

    await log_audit_event(
        db,
        action="member.removed",
        entity_type="membership",
        entity_id=str(target_mem.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"user_id": user_id},
    )

    return MessageResponse(detail="Member removed successfully.")


@router.patch("/{org_slug}/members/roles/batch", response_model=MessageResponse)
async def batch_update_member_roles(
    org_slug: str,
    body: MemberRoleBatchUpdateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("roles.assign", "members.manage")),
):
    """Batch update roles for multiple organization members atomically with final-state anti-lockout check."""
    organization, _ = org_and_mem
    if not body.updates:
        return MessageResponse(detail="No updates provided.")

    org_roles = (
        await db.execute(
            select(Role)
            .options(selectinload(Role.permissions).selectinload(RolePermission.permission))
            .where(Role.organization_id == organization.id)
        )
    ).scalars().all()
    role_by_slug = {r.slug: r for r in org_roles}
    roles_manage_ids = {
        r.id for r in org_roles if any(rp.permission and rp.permission.key == "roles.manage" for rp in r.permissions)
    }

    mems = (
        await db.execute(
            select(OrganizationMembership).where(
                OrganizationMembership.organization_id == organization.id,
                OrganizationMembership.status != "removed",
            )
        )
    ).scalars().all()
    mem_by_uid = {m.user_id: m for m in mems}

    final_role_by_mem: dict[int, int] = {m.id: m.role_id for m in mems}
    for upd in body.updates:
        m = mem_by_uid.get(upd.user_id)
        if not m:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=f"Member user_id={upd.user_id} not found.")
        target_role = role_by_slug.get(upd.role.strip().lower())
        if not target_role:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=f"Role '{upd.role}' is not recognized.")
        final_role_by_mem[m.id] = target_role.id

    if not any(rid in roles_manage_ids for rid in final_role_by_mem.values()):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Anti-lockout: at least one active member in the organization must retain 'roles.manage'.",
        )

    for upd in body.updates:
        m = mem_by_uid[upd.user_id]
        m.role_id = role_by_slug[upd.role.strip().lower()].id

    await db.commit()

    await log_audit_event(
        db,
        action="member.roles_batch_updated",
        entity_type="organization",
        entity_id=str(organization.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"count": len(body.updates)},
    )
    return MessageResponse(detail=f"Updated roles for {len(body.updates)} member(s).")


@router.post("/{org_slug}/members/bulk-remove", response_model=MessageResponse)
async def bulk_remove_organization_members(
    org_slug: str,
    body: MemberBulkRemoveRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("members.manage")),
):
    """Bulk remove multiple members from the organization with self and anti-lockout guards."""
    organization, _ = org_and_mem
    target_ids = set(body.user_ids)
    if not target_ids:
        return MessageResponse(detail="No members selected.")
    if current_user.id in target_ids:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You cannot remove yourself from the organization.",
        )

    org_roles = (
        await db.execute(
            select(Role)
            .options(selectinload(Role.permissions).selectinload(RolePermission.permission))
            .where(Role.organization_id == organization.id)
        )
    ).scalars().all()
    roles_manage_ids = {
        r.id for r in org_roles if any(rp.permission and rp.permission.key == "roles.manage" for rp in r.permissions)
    }

    mems = (
        await db.execute(
            select(OrganizationMembership).where(
                OrganizationMembership.organization_id == organization.id,
                OrganizationMembership.status != "removed",
            )
        )
    ).scalars().all()

    remaining_rm_holders = [
        m for m in mems if m.user_id not in target_ids and m.role_id in roles_manage_ids
    ]
    if not remaining_rm_holders:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Anti-lockout: cannot remove all members holding 'roles.manage'.",
        )

    removed_count = 0
    for m in mems:
        if m.user_id in target_ids:
            m.status = "removed"
            removed_count += 1

    await db.commit()

    await log_audit_event(
        db,
        action="member.bulk_removed",
        entity_type="organization",
        entity_id=str(organization.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"removed_user_ids": list(target_ids)},
    )
    return MessageResponse(detail=f"Removed {removed_count} member(s).")

