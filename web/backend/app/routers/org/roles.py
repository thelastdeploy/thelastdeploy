# web/backend/app/routers/org/roles.py

import re
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import delete, func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core import (
    get_current_organization,
    get_current_user,
    get_db,
    has_org_permission,
    has_platform_permission,
    is_user_platform_admin,
)
from app.models import Organization, OrganizationMembership, Permission, Role, RolePermission, User
from app.schemas import (
    MessageResponse,
    OrgPermissionItemResponse,
    OrgRoleCreateRequest,
    OrgRoleResponse,
    OrgRoleUpdateRequest,
)
from app.services.audit import log_audit_event
from app.services.org.roles import count_active_roles_manage_holders

router = APIRouter()


async def _get_caller_role_ids(mem: OrganizationMembership | None) -> set[int]:
    if not mem or not mem.role_id:
        return set()
    return {mem.role_id}


async def _require_role_manager(
    mem: OrganizationMembership | None,
    user: User,
    db: AsyncSession,
) -> None:
    if await is_user_platform_admin(user, db):
        return
    if mem and await has_org_permission(mem, "roles.manage", user, db):
        return
    raise HTTPException(
        status_code=status.HTTP_403_FORBIDDEN,
        detail="Requires 'roles.manage' permission.",
    )


def _slugify_role(name: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "_", name.strip().lower()).strip("_")
    return slug or "custom_role"


@router.get("/{org_slug}/permissions", response_model=list[OrgPermissionItemResponse])
async def list_org_available_permissions(
    org_slug: str,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List all assignable organization-level permissions."""
    _, mem = org_and_mem
    await _require_role_manager(mem, current_user, db)
    perms = (await db.execute(select(Permission).order_by(Permission.key))).scalars().all()
    return [OrgPermissionItemResponse(key=p.key, description=p.description) for p in perms]


@router.get("/{org_slug}/roles", response_model=list[OrgRoleResponse])
async def list_org_roles(
    org_slug: str,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List all roles defined for this organization with their permissions, member counts, and safety flags."""
    org, mem = org_and_mem
    can_view_roles = (
        await is_user_platform_admin(current_user, db)
        or await has_platform_permission(current_user, "platform.organizations.manage", db)
        or (
            mem is not None
            and (
                await has_org_permission(mem, "roles.view", current_user, db)
                or await has_org_permission(mem, "roles.manage", current_user, db)
                or await has_org_permission(mem, "roles.assign", current_user, db)
            )
        )
    )
    if not can_view_roles:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Requires 'roles.view', 'roles.manage', or 'roles.assign' permission.",
        )

    roles = (
        await db.execute(
            select(Role)
            .options(selectinload(Role.permissions).selectinload(RolePermission.permission))
            .where(Role.organization_id == org.id)
            .order_by(Role.id.asc())
        )
    ).scalars().all()

    counts_rows = (
        await db.execute(
            select(OrganizationMembership.role_id).where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status != "removed",
            )
        )
    ).scalars().all()
    count_map: dict[int, int] = {}
    for rid in counts_rows:
        count_map[rid] = count_map.get(rid, 0) + 1

    caller_role_ids = await _get_caller_role_ids(mem)
    roles_manage_role_ids = {
        r.id
        for r in roles
        if any(rp.permission and rp.permission.key == "roles.manage" for rp in r.permissions)
    }

    result_list: list[OrgRoleResponse] = []
    for r in roles:
        perm_keys = sorted([rp.permission.key for rp in r.permissions if rp.permission])
        m_count = count_map.get(r.id, 0)
        is_caller = r.id in caller_role_ids
        has_roles_manage = r.id in roles_manage_role_ids
        other_rm_roles_exist = len(roles_manage_role_ids - {r.id}) > 0

        can_delete = (
            not is_caller
            and m_count == 0
            and len(roles) > 1
            and (not has_roles_manage or other_rm_roles_exist)
        )
        if not has_roles_manage:
            can_remove_rm = True
        elif is_caller or not other_rm_roles_exist:
            can_remove_rm = False
        elif m_count > 0:
            other_holders = await count_active_roles_manage_holders(
                db, org.id, exclude_role_id=r.id
            )
            can_remove_rm = other_holders > 0
        else:
            can_remove_rm = True

        result_list.append(
            OrgRoleResponse(
                id=r.id,
                organization_id=r.organization_id,
                name=r.name,
                slug=r.slug,
                description=r.description,
                permissions=perm_keys,
                member_count=m_count,
                is_caller_role=is_caller,
                can_delete=can_delete,
                can_remove_roles_manage=can_remove_rm,
                created_at=r.created_at,
            )
        )
    return result_list


@router.post("/{org_slug}/roles", response_model=OrgRoleResponse, status_code=status.HTTP_201_CREATED)
async def create_org_role(
    org_slug: str,
    body: OrgRoleCreateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Create a new custom role for this organization."""
    org, mem = org_and_mem
    await _require_role_manager(mem, current_user, db)

    slug = _slugify_role(body.slug or body.name)
    existing = await db.scalar(
        select(Role).where(Role.organization_id == org.id, Role.slug == slug)
    )
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"A role with slug '{slug}' already exists in this organization.",
        )

    role = Role(
        organization_id=org.id,
        name=body.name.strip(),
        slug=slug,
        description=body.description.strip() if body.description else None,
    )
    db.add(role)
    await db.flush()

    perm_keys = list(dict.fromkeys(k.strip() for k in body.permissions if k.strip()))
    if perm_keys:
        perms = (await db.execute(select(Permission).where(Permission.key.in_(perm_keys)))).scalars().all()
        for p in perms:
            db.add(RolePermission(role_id=role.id, permission_id=p.id))

    await db.commit()
    await db.refresh(role)

    await log_audit_event(
        db,
        action="organization.role.created",
        entity_type="role",
        entity_id=str(role.id),
        actor_user_id=current_user.id,
        organization_id=org.id,
        metadata={"name": role.name, "slug": role.slug, "permissions": perm_keys},
    )

    return OrgRoleResponse(
        id=role.id,
        organization_id=role.organization_id,
        name=role.name,
        slug=role.slug,
        description=role.description,
        permissions=sorted(perm_keys),
        member_count=0,
        created_at=role.created_at,
    )


@router.patch("/{org_slug}/roles/{role_id}", response_model=OrgRoleResponse)
async def update_org_role(
    org_slug: str,
    role_id: int,
    body: OrgRoleUpdateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Update a role's name, description, or permissions within this organization."""
    org, mem = org_and_mem
    await _require_role_manager(mem, current_user, db)

    role = (
        await db.execute(
            select(Role)
            .options(selectinload(Role.permissions).selectinload(RolePermission.permission))
            .where(Role.id == role_id, Role.organization_id == org.id)
        )
    ).scalar_one_or_none()
    if not role:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Role not found in this organization.")

    if body.name is not None:
        role.name = body.name.strip()
    if body.description is not None:
        role.description = body.description.strip() or None

    if body.permissions is not None:
        perm_keys = list(dict.fromkeys(k.strip() for k in body.permissions if k.strip()))
        current_perm_keys = {rp.permission.key for rp in role.permissions if rp.permission}
        if "roles.manage" in current_perm_keys and "roles.manage" not in perm_keys:
            caller_role_ids = await _get_caller_role_ids(mem)
            if role.id in caller_role_ids:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Self-protection: you cannot remove 'roles.manage' from your own role.",
                )

            other_rm_role = await db.scalar(
                select(Role.id)
                .join(RolePermission, RolePermission.role_id == Role.id)
                .join(Permission, Permission.id == RolePermission.permission_id)
                .where(
                    Role.organization_id == org.id,
                    Role.id != role.id,
                    Permission.key == "roles.manage",
                )
                .limit(1)
            )
            if not other_rm_role:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Anti-lockout: at least one role in the organization must retain 'roles.manage'.",
                )

            role_has_active_members = (
                await db.scalar(
                    select(OrganizationMembership.id)
                    .where(
                        OrganizationMembership.role_id == role.id,
                        OrganizationMembership.organization_id == org.id,
                        OrganizationMembership.status != "removed",
                    )
                    .limit(1)
                )
                is not None
            )
            if role_has_active_members:
                other_holders = await count_active_roles_manage_holders(
                    db, org.id, exclude_role_id=role.id
                )
                if other_holders == 0:
                    raise HTTPException(
                        status_code=status.HTTP_400_BAD_REQUEST,
                        detail="Anti-lockout: at least one active member must retain 'roles.manage'.",
                    )

        await db.execute(delete(RolePermission).where(RolePermission.role_id == role.id))
        if perm_keys:
            perms = (await db.execute(select(Permission).where(Permission.key.in_(perm_keys)))).scalars().all()
            for p in perms:
                db.add(RolePermission(role_id=role.id, permission_id=p.id))

    await db.commit()

    updated = (
        await db.execute(
            select(Role)
            .options(selectinload(Role.permissions).selectinload(RolePermission.permission))
            .where(Role.id == role.id)
        )
    ).scalar_one()

    await log_audit_event(
        db,
        action="organization.role.updated",
        entity_type="role",
        entity_id=str(role.id),
        actor_user_id=current_user.id,
        organization_id=org.id,
        metadata={"name": updated.name, "slug": updated.slug},
    )

    return OrgRoleResponse(
        id=updated.id,
        organization_id=updated.organization_id,
        name=updated.name,
        slug=updated.slug,
        description=updated.description,
        permissions=sorted([rp.permission.key for rp in updated.permissions if rp.permission]),
        member_count=0,
        created_at=updated.created_at,
    )


@router.delete("/{org_slug}/roles/{role_id}", response_model=MessageResponse)
async def delete_org_role(
    org_slug: str,
    role_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Delete a role from this organization (with anti-lockout and in-use guards)."""
    org, mem = org_and_mem
    await _require_role_manager(mem, current_user, db)

    role = (
        await db.execute(
            select(Role)
            .options(selectinload(Role.permissions).selectinload(RolePermission.permission))
            .where(Role.id == role_id, Role.organization_id == org.id)
        )
    ).scalar_one_or_none()
    if not role:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Role not found in this organization.")

    caller_role_ids = await _get_caller_role_ids(mem)
    if role.id in caller_role_ids:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Self-protection: you cannot delete your own role.",
        )

    assigned = await db.scalar(
        select(OrganizationMembership.id)
        .where(
            OrganizationMembership.role_id == role.id,
            OrganizationMembership.organization_id == org.id,
            OrganizationMembership.status != "removed",
        )
        .limit(1)
    )
    if assigned:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot delete a role that is currently assigned to active members. Reassign those members first.",
        )

    total_roles = await db.scalar(
        select(func.count(Role.id)).where(Role.organization_id == org.id)
    ) or 0
    if total_roles <= 1:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot delete the last remaining role in the organization.",
        )

    role_has_rm = any(rp.permission and rp.permission.key == "roles.manage" for rp in role.permissions)
    if role_has_rm:
        other_rm_role = await db.scalar(
            select(Role.id)
            .join(RolePermission, RolePermission.role_id == Role.id)
            .join(Permission, Permission.id == RolePermission.permission_id)
            .where(
                Role.organization_id == org.id,
                Role.id != role.id,
                Permission.key == "roles.manage",
            )
            .limit(1)
        )
        if not other_rm_role:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Anti-lockout: cannot delete the last role holding 'roles.manage' in this organization.",
            )

    await db.delete(role)
    await db.commit()

    await log_audit_event(
        db,
        action="organization.role.deleted",
        entity_type="role",
        entity_id=str(role_id),
        actor_user_id=current_user.id,
        organization_id=org.id,
        metadata={"slug": role.slug, "name": role.name},
    )

    return MessageResponse(detail=f"Role '{role.name}' deleted.")

