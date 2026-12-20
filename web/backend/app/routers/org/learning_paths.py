# web/backend/app/routers/org/learning_paths.py

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import (
    get_current_organization,
    get_current_user,
    get_db,
    get_optional_user,
    has_org_permission,
    has_platform_permission,
    is_user_platform_admin,
    require_permission,
)
from app.models import Cohort, CohortMembership, LearningPath, Module, Organization, OrganizationMembership, User
from app.schemas import (
    LearningPathCreateRequest,
    LearningPathResponse,
    LearningPathUpdateRequest,
    MessageResponse,
)
from app.services.audit import log_audit_event
from app.services.curriculum.helpers import ACTIVE_MODULE_STATUSES
from app.settings.service import SettingsService

router = APIRouter()


@router.get("/{org_slug}/learning-paths", response_model=list[LearningPathResponse])
async def list_learning_paths(
    org_slug: str,
    include_inactive: bool = False,
    current_user: User | None = Depends(get_optional_user),
    db: AsyncSession = Depends(get_db),
):
    """
    List learning paths for the organization.
    Platform org ('tld') allows unauthenticated/authenticated public path browsing.
    Non-platform orgs require portal.paths.view for learners, or learning_paths.view/manage for managers.
    """
    organization = await db.scalar(select(Organization).where(Organization.slug == org_slug))
    if not organization:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Organization not found.")

    is_platform_org = organization.type == "platform"
    if is_platform_org and not include_inactive and not current_user:
        stmt = (
            select(LearningPath)
            .where(
                LearningPath.organization_id == organization.id,
                LearningPath.status == "active",
                LearningPath.visibility == "public",
            )
            .order_by(LearningPath.created_at.desc())
        )
        paths = (await db.execute(stmt)).scalars().all()
        return [
            LearningPathResponse(
                id=p.id,
                organization_id=p.organization_id,
                name=p.name,
                slug=p.slug,
                description=p.description,
                visibility=p.visibility,
                status=p.status,
                modules=p.modules or [],
                module_count=len(p.modules or []),
                created_at=p.created_at,
            )
            for p in paths
        ]

    if not current_user:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Authentication required.")

    is_admin = await is_user_platform_admin(current_user, db) or await has_platform_permission(
        current_user, "platform.organizations.manage", db
    )
    caller_mem = await db.scalar(
        select(OrganizationMembership).where(
            OrganizationMembership.organization_id == organization.id,
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.status == "active",
        )
    )
    if not caller_mem and not is_admin:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not an active member of this organization.")

    is_manager = is_admin or (
        await has_org_permission(caller_mem, "learning_paths.manage", current_user, db)
        or await has_org_permission(caller_mem, "learning_paths.view", current_user, db)
    )
    if include_inactive and not is_manager:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Requires learning_paths.view or learning_paths.manage.")

    if not include_inactive and not is_manager and not await has_org_permission(
        caller_mem, "portal.paths.view", current_user, db
    ):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Requires 'portal.paths.view' permission.")

    stmt = select(LearningPath).where(LearningPath.organization_id == organization.id)
    if not (include_inactive and is_manager):
        stmt = stmt.where(LearningPath.status == "active")
    stmt = stmt.order_by(LearningPath.created_at.desc())
    all_paths = (await db.execute(stmt)).scalars().all()

    if is_manager:
        paths = all_paths
    elif not caller_mem:
        paths = []
    else:
        cohort_lp_stmt = (
            select(Cohort.learning_paths)
            .join(CohortMembership, CohortMembership.cohort_id == Cohort.id)
            .where(
                CohortMembership.organization_membership_id == caller_mem.id,
                CohortMembership.removed_at.is_(None),
                Cohort.organization_id == organization.id,
                Cohort.status == "active",
            )
        )
        cohort_lp_res = await db.execute(cohort_lp_stmt)
        allowed_path_refs = set()
        for row in cohort_lp_res.scalars().all():
            if isinstance(row, list):
                for item in row:
                    allowed_path_refs.add(str(item))
                    if isinstance(item, int) or (isinstance(item, str) and item.isdigit()):
                        allowed_path_refs.add(int(item))

        from app.settings.service import SettingsService

        learner_scope = await SettingsService.get_effective_setting(db, organization.id, "content.learner_scope")
        if learner_scope == "enrolled_cohorts":
            paths = [
                p for p in all_paths
                if p.id in allowed_path_refs or str(p.id) in allowed_path_refs or p.slug in allowed_path_refs
            ]
        else:
            paths = [
                p for p in all_paths
                if p.visibility == "public" or p.id in allowed_path_refs or str(p.id) in allowed_path_refs or p.slug in allowed_path_refs
            ]

    return [
        LearningPathResponse(
            id=p.id,
            organization_id=p.organization_id,
            name=p.name,
            slug=p.slug,
            description=p.description,
            visibility=p.visibility,
            status=p.status,
            modules=p.modules or [],
            module_count=len(p.modules or []),
            created_at=p.created_at,
        )
        for p in paths
    ]


@router.post("/{org_slug}/learning-paths", response_model=LearningPathResponse, status_code=status.HTTP_201_CREATED)
async def create_learning_path(
    org_slug: str,
    body: LearningPathCreateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("learning_paths.manage")),
):
    """Create a new learning path within the organization (requires 'learning_paths.manage')."""
    organization, _ = org_and_mem

    existing = await db.scalar(
        select(LearningPath.id).where(
            LearningPath.organization_id == organization.id,
            LearningPath.slug == body.slug.strip(),
            LearningPath.status != "archived",
        )
    )
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Learning path with slug '{body.slug}' already exists in this organization",
        )

    visibility = body.visibility
    if not visibility:
        effective_vis = await SettingsService.get_effective_setting(db, organization.id, "learning_paths.default_visibility")
        visibility = str(effective_vis) if effective_vis else "public"
    if visibility not in ["public", "private"]:
        visibility = "public"

    lp_status = body.status if body.status in ("active", "inactive", "archived") else "active"
    if not body.modules or len(body.modules) == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="A learning path must contain at least one module.",
        )

    valid_mod_ids = set(
        (
            await db.scalars(
                select(Module.id).where(
                    Module.owner_organization_id == organization.id,
                    Module.id.in_(body.modules),
                    Module.status.in_(ACTIVE_MODULE_STATUSES),
                )
            )
        ).all()
    )
    missing = [mid for mid in body.modules if mid not in valid_mod_ids]
    if missing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Modules must be active in this organization's curriculum: {missing}",
        )

    lp = LearningPath(
        organization_id=organization.id,
        name=body.name,
        slug=body.slug.strip(),
        description=body.description,
        visibility=visibility,
        status=lp_status,
        modules=body.modules or [],
        created_by=current_user.id,
    )
    db.add(lp)
    await db.commit()
    await db.refresh(lp)

    await log_audit_event(
        db,
        action="learning_path.created",
        entity_type="learning_path",
        entity_id=str(lp.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"slug": lp.slug, "visibility": lp.visibility, "modules": lp.modules},
    )

    return LearningPathResponse(
        id=lp.id,
        organization_id=lp.organization_id,
        name=lp.name,
        slug=lp.slug,
        description=lp.description,
        visibility=lp.visibility,
        status=lp.status,
        modules=lp.modules or [],
        module_count=len(lp.modules or []),
        created_at=lp.created_at,
    )


@router.patch("/{org_slug}/learning-paths/{path_id}", response_model=LearningPathResponse)
async def update_learning_path(
    org_slug: str,
    path_id: int,
    body: LearningPathUpdateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("learning_paths.manage")),
):
    """Update learning path metadata, visibility, or modules (requires 'learning_paths.manage')."""
    organization, _ = org_and_mem
    lp = await db.scalar(
        select(LearningPath).where(
            LearningPath.id == path_id,
            LearningPath.organization_id == organization.id,
        )
    )
    if not lp:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Learning path not found.")

    if body.name is not None:
        lp.name = body.name.strip()
    if body.description is not None:
        lp.description = body.description
    if body.visibility is not None:
        if body.visibility not in ["public", "private"]:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Visibility must be 'public' or 'private'")
        lp.visibility = body.visibility
    if body.status is not None:
        if body.status not in ("active", "inactive", "archived"):
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Invalid learning path status")
        if body.status in ("inactive", "archived") and lp.status == "active":
            blocking_cohorts = (
                await db.scalars(
                    select(Cohort.name).where(
                        Cohort.organization_id == organization.id,
                        Cohort.status == "active",
                        Cohort.learning_paths.contains([lp.id]),
                    )
                )
            ).all()
            if blocking_cohorts:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail=f"Cannot set learning path '{lp.name}' to {body.status} while used by active cohort(s): {', '.join(blocking_cohorts)}",
                )
        lp.status = body.status
    if body.modules is not None:
        if len(body.modules) == 0:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="A learning path must contain at least one module.",
            )
        valid_mod_ids = set(
            (
                await db.scalars(
                    select(Module.id).where(
                        Module.owner_organization_id == organization.id,
                        Module.id.in_(body.modules),
                        Module.status.in_(ACTIVE_MODULE_STATUSES),
                    )
                )
            ).all()
        )
        missing = [mid for mid in body.modules if mid not in valid_mod_ids]
        if missing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Modules must be active in this organization's curriculum: {missing}",
            )
        lp.modules = body.modules

    db.add(lp)
    await db.commit()
    await db.refresh(lp)

    await log_audit_event(
        db,
        action="learning_path.updated",
        entity_type="learning_path",
        entity_id=str(lp.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"slug": lp.slug, "visibility": lp.visibility, "modules": lp.modules},
    )

    return LearningPathResponse(
        id=lp.id,
        organization_id=lp.organization_id,
        name=lp.name,
        slug=lp.slug,
        description=lp.description,
        visibility=lp.visibility,
        status=lp.status,
        modules=lp.modules or [],
        module_count=len(lp.modules or []),
        created_at=lp.created_at,
    )


@router.delete("/{org_slug}/learning-paths/{path_id}", response_model=MessageResponse)
async def delete_learning_path(
    org_slug: str,
    path_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("learning_paths.manage")),
):
    """Permanently delete a learning path from the database (requires 'learning_paths.manage')."""
    organization, _ = org_and_mem
    lp = await db.scalar(
        select(LearningPath).where(
            LearningPath.id == path_id,
            LearningPath.organization_id == organization.id,
        )
    )
    if not lp:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Learning path not found.")

    if lp.status == "active":
        blocking_cohorts = (
            await db.scalars(
                select(Cohort.name).where(
                    Cohort.organization_id == organization.id,
                    Cohort.status == "active",
                    Cohort.learning_paths.contains([lp.id]),
                )
            )
        ).all()
        if blocking_cohorts:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Cannot delete learning path '{lp.name}' while used by active cohort(s): {', '.join(blocking_cohorts)}",
            )

    cohorts_with_lp = (
        await db.scalars(
            select(Cohort).where(
                Cohort.organization_id == organization.id,
                Cohort.learning_paths.contains([lp.id]),
            )
        )
    ).all()
    for c in cohorts_with_lp:
        c.learning_paths = [pid for pid in (c.learning_paths or []) if pid != lp.id]
        db.add(c)

    lp_slug = lp.slug
    await db.delete(lp)
    await db.commit()

    await log_audit_event(
        db,
        action="learning_path.deleted",
        entity_type="learning_path",
        entity_id=str(path_id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"slug": lp_slug},
    )

    return MessageResponse(detail="Learning path deleted successfully.")

