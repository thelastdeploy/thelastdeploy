# web/backend/app/core/rbac.py

from fastapi import Depends, HTTPException, Request, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.auth import get_current_user
from app.core.db import get_db
from app.models import (
    Organization,
    OrganizationMembership,
    Permission,
    PlatformPermission,
    PlatformUserPermission,
    RolePermission,
    User,
)
from app.onboarding.service import extract_subdomain_org_slug


def _build_org_lookup_stmt(request: Request):
    """Build an explicit org lookup statement from headers, path params, or subdomain; returns None if unspecified."""
    org_id_header = request.headers.get("x-organization-id")
    org_slug_header = (
        request.path_params.get("org_slug")
        or request.path_params.get("slug")
        or request.headers.get("x-organization-slug")
        or request.headers.get("x-organization")
    )

    if org_id_header:
        try:
            target_id = int(org_id_header)
            return select(Organization).where(Organization.id == target_id)
        except ValueError:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Invalid X-Organization-Id header")
    if org_slug_header:
        return select(Organization).where(Organization.slug == org_slug_header.strip())

    host = request.headers.get("x-forwarded-host") or request.headers.get("host")
    subdomain_slug = extract_subdomain_org_slug(host)
    if subdomain_slug:
        return select(Organization).where(Organization.slug == subdomain_slug)
    return None


async def get_request_organization(
    request: Request,
    db: AsyncSession = Depends(get_db),
) -> Organization:
    """
    Publicly resolves the organization context from:
    1. Header 'X-Organization-Id' or 'X-Organization-Slug'
    2. Subdomain ({slug}.org.thelastdeploy.com)
    3. Default platform organization ('The Last Deploy', type='platform')
    Does not require authentication.
    """
    org_stmt = _build_org_lookup_stmt(request)
    if org_stmt is None:
        org_stmt = select(Organization).where(Organization.type == "platform")

    org = (await db.execute(org_stmt)).scalar_one_or_none()
    if not org:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Organization not found")
    return org


async def get_current_organization(
    request: Request,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> tuple[Organization, OrganizationMembership | None]:
    """
    Resolves the organization context from header 'X-Organization-Id' or 'X-Organization-Slug'
    or from host subdomain.
    Defaults to the platform organization ('The Last Deploy') if unprovided.
    Validates that the user has an active membership in that organization.
    """
    org_stmt = _build_org_lookup_stmt(request)
    if org_stmt is None:
        user_platform_mem = await db.scalar(
            select(OrganizationMembership.id)
            .join(Organization, Organization.id == OrganizationMembership.organization_id)
            .where(
                OrganizationMembership.user_id == current_user.id,
                Organization.type == "platform",
                OrganizationMembership.status == "active",
            )
        )
        if user_platform_mem:
            org_stmt = select(Organization).where(Organization.type == "platform")
        else:
            first_mem_org = await db.scalar(
                select(OrganizationMembership.organization_id)
                .where(
                    OrganizationMembership.user_id == current_user.id,
                    OrganizationMembership.status == "active",
                )
                .order_by(OrganizationMembership.joined_at.asc())
            )
            if first_mem_org:
                org_stmt = select(Organization).where(Organization.id == first_mem_org)
            else:
                org_stmt = select(Organization).where(Organization.type == "platform")

    org_result = await db.execute(org_stmt)
    organization = org_result.scalar_one_or_none()
    if not organization:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Organization not found")

    if organization.status == "suspended":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Organization workspace '{organization.slug}' is suspended. Access is blocked.",
        )

    mem_stmt = select(OrganizationMembership).where(
        OrganizationMembership.organization_id == organization.id,
        OrganizationMembership.user_id == current_user.id,
        OrganizationMembership.status == "active",
    )
    mem_result = await db.execute(mem_stmt)
    membership = mem_result.scalar_one_or_none()
    if not membership:
        can_manage = await has_platform_permission(current_user, "platform.organizations.manage", db) or await is_user_platform_admin(current_user, db)
        if can_manage:
            membership = None
        elif organization.type == "platform" or organization.slug == "tld":
            from app.services import get_or_create_platform_membership
            membership = await get_or_create_platform_membership(current_user.id, db)
            await db.commit()
        else:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"You do not have an active membership in organization '{organization.slug}'",
            )

    return organization, membership


def require_permission(permission_key: str):
    """
    Dependency factory: checks if caller's active membership in the current organization
    has the specified permission key through any assigned roles.
    Platform administrators and staff with 'platform.organizations.manage' have root administrative permissions across all organizations.
    """
    async def _dependency(
        org_and_mem: tuple[Organization, OrganizationMembership | None] = Depends(get_current_organization),
        current_user: User = Depends(get_current_user),
        db: AsyncSession = Depends(get_db),
    ) -> OrganizationMembership | None:
        _, membership = org_and_mem
        if await has_platform_permission(current_user, "platform.organizations.manage", db) or await is_user_platform_admin(current_user, db):
            return membership

        if not membership:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Missing required permission: '{permission_key}' in this organization",
            )

        stmt = (
            select(Permission.id)
            .join(RolePermission, RolePermission.permission_id == Permission.id)
            .where(
                RolePermission.role_id == membership.role_id,
                Permission.key == permission_key,
            )
            .limit(1)
        )
        result = await db.execute(stmt)
        if result.scalar_one_or_none() is None:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Missing required permission: '{permission_key}' in this organization",
            )
        return membership

    return _dependency


def require_any_permission(*permission_keys: str):
    """
    Dependency factory: checks if caller's active membership in the current organization
    has ANY of the specified permission keys through any assigned roles.
    """
    async def _dependency(
        org_and_mem: tuple[Organization, OrganizationMembership | None] = Depends(get_current_organization),
        current_user: User = Depends(get_current_user),
        db: AsyncSession = Depends(get_db),
    ) -> OrganizationMembership | None:
        _, membership = org_and_mem
        if await has_platform_permission(current_user, "platform.organizations.manage", db) or await is_user_platform_admin(current_user, db):
            return membership

        if not membership:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Missing required permission: one of {list(permission_keys)} in this organization",
            )

        stmt = (
            select(Permission.id)
            .join(RolePermission, RolePermission.permission_id == Permission.id)
            .where(
                RolePermission.role_id == membership.role_id,
                Permission.key.in_(list(permission_keys)),
            )
            .limit(1)
        )
        result = await db.execute(stmt)
        if result.scalar_one_or_none() is None:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Missing required permission: one of {list(permission_keys)} in this organization",
            )
        return membership

    return _dependency


def require_platform_permission(permission_key: str):
    """
    Dependency factory: checks if caller has platform staff authorization
    with the specified platform permission key.
    """
    async def _dependency(
        current_user: User = Depends(get_current_user),
        db: AsyncSession = Depends(get_db),
    ) -> User:
        if await has_platform_permission(current_user, permission_key, db):
            return current_user
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Requires platform staff permission: '{permission_key}'",
        )

    return _dependency


def require_any_platform_permission(*permission_keys: str):
    """
    Dependency factory: checks if caller has ANY of the specified platform permissions.
    """
    async def _dependency(
        current_user: User = Depends(get_current_user),
        db: AsyncSession = Depends(get_db),
    ) -> User:
        for key in permission_keys:
            if await has_platform_permission(current_user, key, db):
                return current_user
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Requires one of platform staff permissions: {list(permission_keys)}",
        )

    return _dependency


async def has_platform_permission(user: User, permission_key: str, db: AsyncSession) -> bool:
    """Helper to check if a user has a specific platform permission key (pure granular RBAC from DB)."""
    stmt_direct = (
        select(PlatformUserPermission.id)
        .join(PlatformPermission, PlatformPermission.id == PlatformUserPermission.permission_id)
        .where(
            PlatformUserPermission.user_id == user.id,
            PlatformPermission.key.in_([permission_key, f"platform.{permission_key}"]),
        )
        .limit(1)
    )
    return (await db.scalar(stmt_direct)) is not None


async def is_user_maintainer(user: User, db: AsyncSession) -> bool:
    """Helper to check if a user has platform staff rights."""
    stmt_perm = select(PlatformUserPermission.id).where(PlatformUserPermission.user_id == user.id).limit(1)
    return (await db.scalar(stmt_perm)) is not None


async def is_user_platform_admin(user: User, db: AsyncSession) -> bool:
    """Helper to check if a user is a platform administrator with delegation rights."""
    stmt_perm = (
        select(PlatformUserPermission.id)
        .join(PlatformPermission, PlatformPermission.id == PlatformUserPermission.permission_id)
        .where(
            PlatformUserPermission.user_id == user.id,
            PlatformPermission.key == "platform.permissions.manage",
        )
        .limit(1)
    )
    return (await db.scalar(stmt_perm)) is not None


async def has_org_permission(
    membership: OrganizationMembership | None,
    permission_key: str,
    user: User,
    db: AsyncSession,
) -> bool:
    """Helper to check if a user/membership has a specific organization permission key."""
    if await has_platform_permission(user, "platform.organizations.manage", db) or await is_user_platform_admin(user, db):
        return True
    if not membership:
        return False
    stmt = (
        select(Permission.id)
        .join(RolePermission, RolePermission.permission_id == Permission.id)
        .where(
            RolePermission.role_id == membership.role_id,
            Permission.key == permission_key,
        )
        .limit(1)
    )
    result = await db.execute(stmt)
    return result.scalar_one_or_none() is not None

