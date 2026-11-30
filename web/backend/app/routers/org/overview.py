# web/backend/app/routers/org/overview.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core import (
    get_current_user,
    get_db,
    has_platform_permission,
    is_user_platform_admin,
    require_platform_permission,
)
from app.models import Organization, OrganizationMembership, Permission, User
from app.schemas import OrganizationCreateRequest, OrganizationResponse
from app.services.audit import log_audit_event
from app.services.org.roles import get_role_permissions_map, seed_default_org_roles
from app.settings.service import SettingsService

router = APIRouter()


@router.get("", response_model=list[OrganizationResponse])
async def list_user_organizations(
    include_suspended: bool = False,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List all organizations the current user belongs to, along with their roles, permissions, and XP in each.
    If caller has workspace management or view authority, all active organizations are dynamically included.
    When include_suspended is True (and caller has platform authority), suspended organizations are also included.
    """
    has_manage_authority = (
        await has_platform_permission(current_user, "platform.organizations.manage", db)
        or await is_user_platform_admin(current_user, db)
    )
    has_view_authority = has_manage_authority or await has_platform_permission(
        current_user, "platform.organizations.view", db
    )

    allow_suspended = include_suspended and has_view_authority

    stmt = (
        select(OrganizationMembership)
        .options(
            selectinload(OrganizationMembership.organization),
            selectinload(OrganizationMembership.role),
        )
        .join(Organization, Organization.id == OrganizationMembership.organization_id)
        .where(
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.status != "removed",
        )
    )
    if not allow_suspended:
        stmt = stmt.where(Organization.status == "active")

    stmt = stmt.order_by(OrganizationMembership.joined_at.asc())
    memberships = (await db.execute(stmt)).scalars().all()

    role_ids = [m.role_id for m in memberships if m.role_id]
    role_perms_map = await get_role_permissions_map(db, role_ids)
    all_perm_keys = (
        sorted((await db.execute(select(Permission.key))).scalars().all())
        if has_manage_authority
        else []
    )

    existing_org_ids = set()
    responses = []
    for m in memberships:
        org = m.organization
        existing_org_ids.add(org.id)
        role_slugs = [m.role.slug] if m.role else []
        if has_manage_authority and "admin" not in role_slugs:
            role_slugs.append("admin")
        perms = all_perm_keys if has_manage_authority else role_perms_map.get(m.role_id, [])
        responses.append(
            OrganizationResponse(
                id=org.id,
                name=org.name,
                slug=org.slug,
                type=org.type,
                is_platform=org.is_platform,
                status=org.status,
                domains=org.domains or [],
                roles=role_slugs,
                permissions=perms,
                total_xp=m.total_xp,
                unverified_xp=m.unverified_xp,
                joined_at=m.joined_at,
                is_member=True,
            )
        )

    if has_view_authority:
        org_query = select(Organization)
        if not allow_suspended:
            org_query = org_query.where(Organization.status == "active")
        all_orgs = (await db.execute(org_query)).scalars().all()
        for o in all_orgs:
            if o.id not in existing_org_ids:
                responses.append(
                    OrganizationResponse(
                        id=o.id,
                        name=o.name,
                        slug=o.slug,
                        type=o.type,
                        is_platform=o.is_platform,
                        status=o.status,
                        domains=o.domains or [],
                        roles=["platform_admin", "admin"] if has_manage_authority else [],
                        permissions=all_perm_keys if has_manage_authority else [],
                        total_xp=0,
                        unverified_xp=0,
                        joined_at=o.created_at,
                        is_member=False,
                    )
                )

    return responses


@router.get("/{org_slug}", response_model=OrganizationResponse)
async def get_organization(
    org_slug: str,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Get details of a specific organization if user is an active member or has workspace authority."""
    has_manage_authority = (
        await has_platform_permission(current_user, "platform.organizations.manage", db)
        or await is_user_platform_admin(current_user, db)
    )
    has_view_authority = has_manage_authority or await has_platform_permission(
        current_user, "platform.organizations.view", db
    )

    org = await db.scalar(select(Organization).where(Organization.slug == org_slug))
    if not org:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Organization '{org_slug}' not found.",
        )

    if org.status == "suspended":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Organization workspace '{org_slug}' is suspended. Access is blocked.",
        )

    stmt = (
        select(OrganizationMembership)
        .options(selectinload(OrganizationMembership.role))
        .where(
            OrganizationMembership.organization_id == org.id,
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.status == "active",
        )
    )
    m = (await db.execute(stmt)).scalar_one_or_none()

    if not m and not has_view_authority:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Access denied. You do not have permission to view or manage workspace '{org_slug}'.",
        )

    all_perm_keys = (
        sorted((await db.execute(select(Permission.key))).scalars().all())
        if has_manage_authority
        else []
    )

    if m:
        role_slugs = [m.role.slug] if m.role else []
        if has_manage_authority and "admin" not in role_slugs:
            role_slugs.append("admin")
        role_perms_map = await get_role_permissions_map(db, [m.role_id] if m.role_id else [])
        perms = all_perm_keys if has_manage_authority else role_perms_map.get(m.role_id, [])
        return OrganizationResponse(
            id=org.id,
            name=org.name,
            slug=org.slug,
            type=org.type,
            is_platform=org.is_platform,
            status=org.status,
            domains=org.domains or [],
            roles=role_slugs,
            permissions=perms,
            total_xp=m.total_xp,
            unverified_xp=m.unverified_xp,
            joined_at=m.joined_at,
            is_member=True,
        )

    return OrganizationResponse(
        id=org.id,
        name=org.name,
        slug=org.slug,
        type=org.type,
        is_platform=org.is_platform,
        status=org.status,
        domains=org.domains or [],
        roles=["platform_admin", "admin"] if has_manage_authority else [],
        permissions=all_perm_keys if has_manage_authority else [],
        total_xp=0,
        unverified_xp=0,
        joined_at=org.created_at,
        is_member=False,
    )


@router.post("", response_model=OrganizationResponse, status_code=status.HTTP_201_CREATED)
async def provision_organization(
    body: OrganizationCreateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: User = Depends(require_platform_permission("platform.organizations.create")),
):
    """Platform staff only: provision a new organization."""
    existing = await db.scalar(select(Organization.id).where(Organization.slug == body.slug.strip()))
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Organization slug '{body.slug}' is already taken",
        )

    clean_domains = list(dict.fromkeys(d.strip().lower() for d in body.domains if d.strip()))
    org = Organization(
        name=body.name,
        slug=body.slug.strip(),
        type=body.type,
        domains=clean_domains,
        status="active",
    )
    db.add(org)
    await db.flush()

    seeded_roles = await seed_default_org_roles(db, org.id)
    owner_role = seeded_roles.get("owner")

    membership = OrganizationMembership(
        organization_id=org.id,
        user_id=current_user.id,
        role_id=owner_role.id,
        status="active",
    )
    db.add(membership)
    await db.flush()

    await SettingsService.initialize_organization_settings(db, org.id, tier="free", auto_commit=False)

    await db.commit()
    await db.refresh(org)

    await log_audit_event(
        db,
        action="organization.provisioned",
        entity_type="organization",
        entity_id=str(org.id),
        actor_user_id=current_user.id,
        organization_id=org.id,
        metadata={"slug": org.slug, "type": org.type},
    )

    return OrganizationResponse(
        id=org.id,
        name=org.name,
        slug=org.slug,
        type=org.type,
        is_platform=org.is_platform,
        status=org.status,
        domains=org.domains or [],
        roles=["owner"] if owner_role else [],
        total_xp=0,
        unverified_xp=0,
        joined_at=membership.joined_at,
    )

