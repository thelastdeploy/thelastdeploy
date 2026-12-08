# web/backend/app/services/org/roles.py

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.models import (
    Organization,
    OrganizationMembership,
    Permission,
    Role,
    RolePermission,
)

DEFAULT_ORG_ROLE_SPECS: list[tuple[str, str, str, list[str]]] = [
    (
        "Owner",
        "owner",
        "Full organization ownership including role management",
        [
            "workspace.overview.view", "analytics.view", "analytics.export", "audit.view",
            "cohorts.view", "cohorts.manage", "cohorts.members.manage",
            "content.view", "content.publish", "content.verify", "content.status.manage", "content.delete",
            "invitations.view", "invitations.manage", "access_requests.view", "access_requests.manage",
            "learning_paths.view", "learning_paths.manage",
            "members.view", "members.delete",
            "portal.modules.view", "portal.paths.view", "portal.cohorts.view",
            "roles.view", "roles.manage", "roles.assign",
            "settings.view", "settings.analytics.manage", "settings.cohorts.manage",
            "settings.content.manage", "settings.learning_paths.manage",
            "settings.onboarding.manage", "settings.security.manage",
        ],
    ),
    (
        "Admin",
        "admin",
        "Organization administrator",
        [
            "workspace.overview.view", "analytics.view", "analytics.export", "audit.view",
            "cohorts.view", "cohorts.manage", "cohorts.members.manage",
            "content.view", "content.publish", "content.verify", "content.status.manage", "content.delete",
            "invitations.view", "invitations.manage", "access_requests.view", "access_requests.manage",
            "learning_paths.view", "learning_paths.manage",
            "members.view", "members.delete",
            "portal.modules.view", "portal.paths.view", "portal.cohorts.view",
            "roles.view", "roles.assign",
            "settings.view", "settings.analytics.manage", "settings.cohorts.manage",
            "settings.content.manage", "settings.learning_paths.manage",
            "settings.onboarding.manage",
        ],
    ),
    (
        "Instructor",
        "instructor",
        "Cohort and curriculum instructor",
        [
            "analytics.view", "cohorts.view", "cohorts.manage", "cohorts.members.manage",
            "content.view", "content.publish", "content.status.manage",
            "learning_paths.view", "learning_paths.manage", "members.view",
            "portal.modules.view", "portal.paths.view", "portal.cohorts.view",
        ],
    ),
    (
        "Learner",
        "learner",
        "Standard organization learner",
        ["portal.modules.view", "portal.paths.view", "portal.cohorts.view"],
    ),
]


async def resolve_default_org_role(
    db: AsyncSession,
    organization_id: int,
    preferred_slug: str = "learner",
) -> Role | None:
    """Resolve preferred default role in an org, falling back to the lowest-privilege role if deleted/renamed."""
    preferred = await db.scalar(
        select(Role).where(Role.organization_id == organization_id, Role.slug == preferred_slug)
    )
    if preferred:
        return preferred

    roles = (
        await db.execute(
            select(Role)
            .options(selectinload(Role.permissions).selectinload(RolePermission.permission))
            .where(Role.organization_id == organization_id)
        )
    ).scalars().all()
    if not roles:
        return None

    def _sort_key(r: Role) -> tuple[int, int, int]:
        perm_keys = {rp.permission.key for rp in r.permissions if rp.permission}
        has_critical = 1 if "roles.manage" in perm_keys else 0
        return (has_critical, len(perm_keys), r.id)

    return min(roles, key=_sort_key)


async def seed_default_org_roles(db: AsyncSession, organization_id: int) -> dict[str, Role]:
    """Create the 4 default roles with their default permissions for a new organization."""
    perms_res = await db.execute(select(Permission))
    perm_by_key = {p.key: p for p in perms_res.scalars().all()}

    created: dict[str, Role] = {}
    for name, slug, description, perm_keys in DEFAULT_ORG_ROLE_SPECS:
        role = Role(
            organization_id=organization_id,
            name=name,
            slug=slug,
            description=description,
        )
        db.add(role)
        await db.flush()

        for pk in perm_keys:
            perm = perm_by_key.get(pk)
            if perm:
                db.add(RolePermission(role_id=role.id, permission_id=perm.id))

        created[slug] = role

    await db.flush()
    return created


async def get_or_create_platform_membership(
    user_id: int,
    db: AsyncSession,
    role_slug: str = "learner",
) -> OrganizationMembership:
    """
    Ensure the user has an active membership in the platform organization ('The Last Deploy').
    Creates one with the specified role if it does not already exist.
    """
    plat_org = await db.scalar(
        select(Organization).where(
            (Organization.type == "platform") | (Organization.slug == "tld")
        )
    )
    if not plat_org:
        raise RuntimeError("Platform organization not found in database.")

    mem = await db.scalar(
        select(OrganizationMembership).where(
            OrganizationMembership.user_id == user_id,
            OrganizationMembership.organization_id == plat_org.id,
            OrganizationMembership.status != "removed",
        )
    )
    if mem:
        return mem

    role = await resolve_default_org_role(db, plat_org.id, preferred_slug=role_slug)
    if not role:
        raise ValueError(f"No roles exist in organization {plat_org.slug}")

    mem = OrganizationMembership(
        organization_id=plat_org.id,
        user_id=user_id,
        role_id=role.id,
        status="active",
        total_xp=0,
        unverified_xp=0,
    )
    db.add(mem)
    await db.flush()

    return mem


async def get_role_permissions_map(db: AsyncSession, role_ids: list[int]) -> dict[int, list[str]]:
    """Return a sorted map of role_id -> permission keys for the given role IDs."""
    if not role_ids:
        return {}
    rows = (
        await db.execute(
            select(RolePermission.role_id, Permission.key)
            .join(Permission, Permission.id == RolePermission.permission_id)
            .where(RolePermission.role_id.in_(role_ids))
        )
    ).all()
    perms_by_role: dict[int, list[str]] = {rid: [] for rid in role_ids}
    for rid, key in rows:
        perms_by_role.setdefault(rid, []).append(key)
    return {rid: sorted(set(keys)) for rid, keys in perms_by_role.items()}


async def count_active_roles_manage_holders(
    db: AsyncSession,
    org_id: int,
    exclude_membership_id: int | None = None,
    exclude_role_id: int | None = None,
) -> int:
    """Count active organization members whose role includes 'roles.manage'."""
    stmt = (
        select(func.count(func.distinct(OrganizationMembership.id)))
        .join(RolePermission, RolePermission.role_id == OrganizationMembership.role_id)
        .join(Permission, Permission.id == RolePermission.permission_id)
        .where(
            OrganizationMembership.organization_id == org_id,
            OrganizationMembership.status != "removed",
            Permission.key == "roles.manage",
        )
    )
    if exclude_membership_id is not None:
        stmt = stmt.where(OrganizationMembership.id != exclude_membership_id)
    if exclude_role_id is not None:
        stmt = stmt.where(OrganizationMembership.role_id != exclude_role_id)
    return (await db.scalar(stmt)) or 0

