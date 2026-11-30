# web/backend/app/routers/org/curriculum.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core import (
    get_current_user,
    get_db,
    has_org_permission,
    has_platform_permission,
    is_user_platform_admin,
)
from app.models import Module, Organization, OrganizationMembership, Section, User
from app.schemas import AdoptModuleRequest, AuthorInfo, MessageResponse, ModuleListItem
from app.services.audit import log_audit_event

router = APIRouter()


async def _resolve_org_curriculum_access(
    org_slug: str,
    current_user: User,
    db: AsyncSession,
    required_permissions: tuple[str, ...],
) -> Organization:
    """Resolve organization by slug and verify caller has one of the required curriculum permissions."""
    org = await db.scalar(select(Organization).where(Organization.slug == org_slug.strip()))
    if not org:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Organization not found")

    mem = await db.scalar(
        select(OrganizationMembership).where(
            OrganizationMembership.organization_id == org.id,
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.status == "active",
        )
    )
    is_platform_admin = await is_user_platform_admin(current_user, db) or await has_platform_permission(
        current_user, "platform.organizations.manage", db
    )
    can_access = mem is not None and any(
        [await has_org_permission(mem, perm, current_user, db) for perm in required_permissions]
    )
    if not can_access and not is_platform_admin:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Requires {' or '.join(required_permissions)} permission",
        )
    return org


@router.get("/{org_slug}/curriculum", response_model=list[ModuleListItem])
async def list_organization_curriculum(
    org_slug: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """List all modules belonging to this organization's workspace catalog."""
    org = await _resolve_org_curriculum_access(org_slug, current_user, db, ("content.publish", "content.verify"))

    stmt = (
        select(Module)
        .options(selectinload(Module.author))
        .where(
            Module.owner_organization_id == org.id,
            Module.status != "draft",
        )
        .order_by(Module.title.asc())
    )
    modules = (await db.execute(stmt)).scalars().all()

    return [
        ModuleListItem(
            id=m.id,
            title=m.title,
            description=m.description,
            topic=m.topic,
            difficulty=m.difficulty,
            estimated_minutes=m.estimated_minutes,
            total_xp=m.total_xp,
            total_sections=len(m.sections or []),
            completed_sections=0,
            version=m.version,
            author=AuthorInfo(name=m.author.username, is_official=False) if m.author else AuthorInfo(name="The Last Deploy", is_official=True),
            status=m.status,
            is_official_verified=(m.status == "verified"),
        )
        for m in modules
    ]


@router.get("/{org_slug}/curriculum/available", response_model=list[ModuleListItem])
async def list_available_tld_modules(
    org_slug: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """List official platform modules available to be directly adopted into this workspace."""
    org = await _resolve_org_curriculum_access(org_slug, current_user, db, ("content.publish",))

    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))
    if not platform_org_id:
        return []

    org_mod_ids = set((await db.scalars(
        select(Module.id).where(Module.owner_organization_id == org.id)
    )).all())

    stmt = (
        select(Module)
        .options(selectinload(Module.author))
        .where(
            Module.owner_organization_id == platform_org_id,
            Module.status.in_(["verified", "published"]),
        )
        .order_by(Module.title.asc())
    )
    tld_modules = (await db.execute(stmt)).scalars().all()

    return [
        ModuleListItem(
            id=m.id,
            title=m.title,
            description=m.description,
            topic=m.topic,
            difficulty=m.difficulty,
            estimated_minutes=m.estimated_minutes,
            total_xp=m.total_xp,
            total_sections=len(m.sections or []),
            completed_sections=0,
            version=m.version,
            author=AuthorInfo(name="The Last Deploy", is_official=True),
            status=m.status,
            is_official_verified=True,
        )
        for m in tld_modules
        if m.id not in org_mod_ids
    ]


@router.post("/{org_slug}/curriculum/adopt", response_model=ModuleListItem, status_code=status.HTTP_201_CREATED)
async def adopt_tld_module(
    org_slug: str,
    body: AdoptModuleRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Directly adopt an official TLD module into the organization workspace without modifying sections."""
    org = await _resolve_org_curriculum_access(org_slug, current_user, db, ("content.publish",))

    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))
    if not platform_org_id:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail="Platform organization not configured")

    tld_mod = (await db.execute(
        select(Module).where(
            Module.id == body.tld_module_id,
            Module.owner_organization_id == platform_org_id,
        )
    )).scalar_one_or_none()
    if not tld_mod:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=f"Official TLD module '{body.tld_module_id}' not found")

    target_id = (body.custom_id or tld_mod.id).strip()
    if not target_id:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Module ID cannot be empty")

    existing = await db.scalar(
        select(Module.id).where(
            Module.id == target_id,
            Module.owner_organization_id == org.id,
        )
    )
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Module '{target_id}' is already present in this organization's workspace",
        )

    sec_ids = tld_mod.sections or []
    if sec_ids:
        valid_sec_ids = set((await db.scalars(
            select(Section.id).where(
                Section.id.in_(sec_ids),
                Section.owner_organization_id.in_([platform_org_id, org.id]),
            )
        )).all())
        missing_secs = [sid for sid in sec_ids if sid not in valid_sec_ids]
        if missing_secs:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Integrity check failed: Referenced sections not found in platform or org: {missing_secs}",
            )

    target_title = (body.custom_title or tld_mod.title).strip()
    new_mod = Module(
        id=target_id,
        owner_organization_id=org.id,
        title=target_title,
        description=tld_mod.description,
        topic=tld_mod.topic,
        difficulty=tld_mod.difficulty,
        estimated_minutes=tld_mod.estimated_minutes,
        version=tld_mod.version,
        total_xp=tld_mod.total_xp,
        sections=tld_mod.sections,
        shared_seed=tld_mod.shared_seed,
        author_id=current_user.id,
        status="verified",
        content_hash=tld_mod.content_hash,
    )
    db.add(new_mod)
    await db.commit()
    await db.refresh(new_mod)

    await log_audit_event(
        db,
        action="organization.curriculum.adopt",
        entity_type="module",
        entity_id=new_mod.id,
        actor_user_id=current_user.id,
        organization_id=org.id,
        metadata={"adopted_from": tld_mod.id, "module_id": new_mod.id, "title": new_mod.title},
    )

    return ModuleListItem(
        id=new_mod.id,
        title=new_mod.title,
        description=new_mod.description,
        topic=new_mod.topic,
        difficulty=new_mod.difficulty,
        estimated_minutes=new_mod.estimated_minutes,
        total_xp=new_mod.total_xp,
        total_sections=len(new_mod.sections or []),
        completed_sections=0,
        version=new_mod.version,
        author=AuthorInfo(name="The Last Deploy", is_official=True),
        status=new_mod.status,
        is_official_verified=True,
    )


@router.delete("/{org_slug}/curriculum/{module_id}", response_model=MessageResponse)
async def remove_organization_module(
    org_slug: str,
    module_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Remove a module from the organization workspace."""
    org = await _resolve_org_curriculum_access(org_slug, current_user, db, ("content.publish",))

    mod = (await db.execute(
        select(Module).where(
            Module.id == module_id,
            Module.owner_organization_id == org.id,
        )
    )).scalar_one_or_none()
    if not mod:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Module not found in this organization")

    await db.delete(mod)
    await db.commit()

    await log_audit_event(
        db,
        action="organization.curriculum.remove",
        entity_type="module",
        entity_id=module_id,
        actor_user_id=current_user.id,
        organization_id=org.id,
        metadata={"module_id": module_id},
    )

    return MessageResponse(detail=f"Module '{module_id}' successfully removed from {org.name}.")

