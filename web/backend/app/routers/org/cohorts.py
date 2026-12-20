# web/backend/app/routers/org/cohorts.py

from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core import (
    get_current_organization,
    get_current_user,
    get_db,
    get_optional_user,
    has_org_permission,
    has_platform_permission,
    is_user_platform_admin,
    require_any_permission,
    require_permission,
)
from app.models import (
    Cohort,
    CohortEnrollmentRequest,
    CohortMembership,
    LearningPath,
    Organization,
    OrganizationMembership,
    User,
)
from app.schemas import (
    CohortCreateRequest,
    CohortEnrollmentRequestResponse,
    CohortMemberAddRequest,
    CohortMemberResponse,
    CohortResponse,
    CohortUpdateRequest,
    MessageResponse,
)
from app.services.audit import log_audit_event
from app.settings.service import SettingsService

router = APIRouter()


@router.get("/{org_slug}/cohorts/{cohort_id}/members", response_model=list[CohortMemberResponse])
async def list_cohort_members(
    org_slug: str,
    cohort_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("cohorts.view", "cohorts.manage", "cohorts.members.manage")),
):
    """List enrolled students in a cohort."""
    organization, _ = org_and_mem
    cohort = await db.scalar(
        select(Cohort).where(Cohort.id == cohort_id, Cohort.organization_id == organization.id)
    )
    if not cohort:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Cohort not found.")

    stmt = (
        select(CohortMembership, OrganizationMembership, User)
        .join(OrganizationMembership, CohortMembership.organization_membership_id == OrganizationMembership.id)
        .join(User, OrganizationMembership.user_id == User.id)
        .where(
            CohortMembership.cohort_id == cohort.id,
            CohortMembership.removed_at.is_(None),
            OrganizationMembership.status == "active",
        )
        .order_by(CohortMembership.joined_at.asc())
    )
    rows = (await db.execute(stmt)).all()

    return [
        CohortMemberResponse(
            membership_id=om.id,
            cohort_membership_id=cm.id,
            user_id=u.id,
            username=u.username,
            email=u.email,
            total_xp=om.total_xp,
            joined_at=cm.joined_at,
        )
        for cm, om, u in rows
    ]


@router.get("/{org_slug}/cohorts", response_model=list[CohortResponse])
async def list_cohorts(
    org_slug: str,
    include_inactive: bool = False,
    current_user: User | None = Depends(get_optional_user),
    db: AsyncSession = Depends(get_db),
):
    """
    List cohorts in the organization.
    Platform org ('tld') allows public browsing of active cohorts.
    Non-platform orgs require portal.cohorts.view for learners or cohorts.view/manage for managers.
    """
    organization = await db.scalar(select(Organization).where(Organization.slug == org_slug))
    if not organization:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Organization not found.")

    if organization.type == "platform" and not include_inactive and not current_user:
        stmt = select(Cohort).where(Cohort.organization_id == organization.id, Cohort.status == "active").order_by(Cohort.created_at.desc())
        cohorts = (await db.execute(stmt)).scalars().all()
        return [
            CohortResponse(
                id=c.id,
                organization_id=c.organization_id,
                name=c.name,
                description=c.description,
                status=c.status,
                learning_paths=c.learning_paths or [],
                starts_at=c.starts_at,
                ends_at=c.ends_at,
                created_at=c.created_at,
                enrollment_status="enrolled",
            )
            for c in cohorts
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

    can_view_all = is_admin or (
        await has_org_permission(caller_mem, "cohorts.manage", current_user, db)
        or await has_org_permission(caller_mem, "cohorts.view", current_user, db)
        or await has_org_permission(caller_mem, "cohorts.members.manage", current_user, db)
    )
    if include_inactive and not can_view_all:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Requires cohorts.view or cohorts.manage permission.")

    if not include_inactive and not can_view_all and not await has_org_permission(
        caller_mem, "portal.cohorts.view", current_user, db
    ):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Requires 'portal.cohorts.view' permission.")

    stmt = select(Cohort).where(Cohort.organization_id == organization.id)
    if not (include_inactive and can_view_all):
        stmt = stmt.where(Cohort.status == "active")
    stmt = stmt.order_by(Cohort.created_at.desc())
    cohorts = (await db.execute(stmt)).scalars().all()

    enrolled_ids: set[int] = set()
    req_status_map: dict[int, str] = {}
    if caller_mem:
        enrolled_ids = set(
            (
                await db.scalars(
                    select(CohortMembership.cohort_id).where(
                        CohortMembership.organization_membership_id == caller_mem.id,
                        CohortMembership.removed_at.is_(None),
                    )
                )
            ).all()
        )
        req_rows = (
            await db.execute(
                select(CohortEnrollmentRequest.cohort_id, CohortEnrollmentRequest.status).where(
                    CohortEnrollmentRequest.organization_membership_id == caller_mem.id
                )
            )
        ).all()
        req_status_map = {cid: st for cid, st in req_rows}

    if not include_inactive and not can_view_all:
        vis = await SettingsService.get_effective_setting(db, organization.id, "cohorts.learner_visibility")
        if vis == "enrolled_only":
            cohorts = [c for c in cohorts if c.id in enrolled_ids]

    return [
        CohortResponse(
            id=c.id,
            organization_id=c.organization_id,
            name=c.name,
            description=c.description,
            status=c.status,
            learning_paths=c.learning_paths or [],
            starts_at=c.starts_at,
            ends_at=c.ends_at,
            created_at=c.created_at,
            enrollment_status=(
                "enrolled"
                if c.id in enrolled_ids
                else req_status_map.get(c.id, "none")
            ),
        )
        for c in cohorts
    ]


@router.post("/{org_slug}/cohorts", response_model=CohortResponse, status_code=status.HTTP_201_CREATED)
async def create_cohort(
    org_slug: str,
    body: CohortCreateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("cohorts.manage")),
):
    """Create a new cohort within the organization (requires 'cohorts.manage')."""
    organization, _ = org_and_mem
    valid_statuses = {"active", "upcoming", "inactive", "completed", "archived"}
    cohort_status = body.status if body.status in valid_statuses else "active"

    if not body.learning_paths or len(body.learning_paths) == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="A cohort must have at least one learning path.",
        )

    valid_lp_ids = set(
        (
            await db.scalars(
                select(LearningPath.id).where(
                    LearningPath.organization_id == organization.id,
                    LearningPath.id.in_(body.learning_paths),
                    LearningPath.status != "archived",
                )
            )
        ).all()
    )
    missing_lps = [lid for lid in body.learning_paths if lid not in valid_lp_ids]
    if missing_lps:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Learning paths not found in this organization: {missing_lps}",
        )

    if cohort_status == "active":
        max_cohorts = await SettingsService.get_effective_setting(db, organization.id, "cohorts.max_active_cohorts")
        if max_cohorts is not None:
            active_count = await db.scalar(
                select(func.count(Cohort.id)).where(
                    Cohort.organization_id == organization.id,
                    Cohort.status == "active",
                )
            ) or 0
            if active_count >= int(max_cohorts):
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail=f"Maximum active cohorts limit ({max_cohorts}) reached for this organization.",
                )
    cohort = Cohort(
        organization_id=organization.id,
        name=body.name,
        description=body.description,
        status=cohort_status,
        learning_paths=body.learning_paths or [],
        starts_at=body.starts_at,
        ends_at=body.ends_at,
        created_by=current_user.id,
    )
    db.add(cohort)
    await db.commit()
    await db.refresh(cohort)

    await log_audit_event(
        db,
        action="cohort.created",
        entity_type="cohort",
        entity_id=str(cohort.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"name": cohort.name, "learning_paths": cohort.learning_paths},
    )

    return CohortResponse(
        id=cohort.id,
        organization_id=cohort.organization_id,
        name=cohort.name,
        description=cohort.description,
        status=cohort.status,
        learning_paths=cohort.learning_paths or [],
        starts_at=cohort.starts_at,
        ends_at=cohort.ends_at,
        created_at=cohort.created_at,
    )


@router.patch("/{org_slug}/cohorts/{cohort_id}", response_model=CohortResponse)
async def update_cohort(
    org_slug: str,
    cohort_id: int,
    body: CohortUpdateRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("cohorts.manage")),
):
    """Update an existing cohort (requires 'cohorts.manage')."""
    organization, _ = org_and_mem
    cohort = await db.scalar(
        select(Cohort).where(Cohort.id == cohort_id, Cohort.organization_id == organization.id)
    )
    if not cohort:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Cohort not found.")

    if body.name is not None:
        cohort.name = body.name.strip()
    if body.description is not None:
        cohort.description = body.description
    if body.status is not None:
        if body.status not in {"active", "upcoming", "inactive", "completed", "archived"}:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Invalid cohort status.")
        if body.status == "active" and cohort.status != "active":
            max_cohorts = await SettingsService.get_effective_setting(db, organization.id, "cohorts.max_active_cohorts")
            if max_cohorts is not None:
                active_count = await db.scalar(
                    select(func.count(Cohort.id)).where(
                        Cohort.organization_id == organization.id,
                        Cohort.status == "active",
                    )
                ) or 0
                if active_count >= int(max_cohorts):
                    raise HTTPException(
                        status_code=status.HTTP_403_FORBIDDEN,
                        detail=f"Maximum active cohorts limit ({max_cohorts}) reached for this organization.",
                    )
        cohort.status = body.status
    if body.learning_paths is not None:
        if len(body.learning_paths) == 0:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="A cohort must have at least one learning path.",
            )
        valid_lp_ids = set(
            (
                await db.scalars(
                    select(LearningPath.id).where(
                        LearningPath.organization_id == organization.id,
                        LearningPath.id.in_(body.learning_paths),
                        LearningPath.status != "archived",
                    )
                )
            ).all()
        )
        missing_lps = [lid for lid in body.learning_paths if lid not in valid_lp_ids]
        if missing_lps:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Learning paths not found in this organization: {missing_lps}",
            )
        cohort.learning_paths = body.learning_paths
    if body.starts_at is not None:
        cohort.starts_at = body.starts_at
    if body.ends_at is not None:
        cohort.ends_at = body.ends_at

    db.add(cohort)
    await db.commit()
    await db.refresh(cohort)

    await log_audit_event(
        db,
        action="cohort.updated",
        entity_type="cohort",
        entity_id=str(cohort.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"name": cohort.name, "learning_paths": cohort.learning_paths},
    )

    return CohortResponse(
        id=cohort.id,
        organization_id=cohort.organization_id,
        name=cohort.name,
        description=cohort.description,
        status=cohort.status,
        learning_paths=cohort.learning_paths or [],
        starts_at=cohort.starts_at,
        ends_at=cohort.ends_at,
        created_at=cohort.created_at,
    )


@router.delete("/{org_slug}/cohorts/{cohort_id}", response_model=MessageResponse)
async def delete_cohort(
    org_slug: str,
    cohort_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("cohorts.manage")),
):
    """Permanently delete a cohort from the database (requires 'cohorts.manage')."""
    organization, _ = org_and_mem
    cohort = await db.scalar(
        select(Cohort).where(Cohort.id == cohort_id, Cohort.organization_id == organization.id)
    )
    if not cohort:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Cohort not found.")

    cohort_name = cohort.name
    await db.delete(cohort)
    await db.commit()

    await log_audit_event(
        db,
        action="cohort.deleted",
        entity_type="cohort",
        entity_id=str(cohort_id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"name": cohort_name},
    )
    return MessageResponse(detail="Cohort deleted successfully.")


@router.post("/{org_slug}/cohorts/{cohort_id}/members", response_model=CohortMemberResponse, status_code=status.HTTP_201_CREATED)
async def add_cohort_member(
    org_slug: str,
    cohort_id: int,
    body: CohortMemberAddRequest,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("cohorts.members.manage", "cohorts.manage")),
):
    """Enroll an organization member into a cohort."""
    organization, _ = org_and_mem
    cohort = await db.scalar(
        select(Cohort).where(Cohort.id == cohort_id, Cohort.organization_id == organization.id)
    )
    if not cohort:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Cohort not found.")

    target_mem = await db.scalar(
        select(OrganizationMembership)
        .options(selectinload(OrganizationMembership.user))
        .where(
            OrganizationMembership.organization_id == organization.id,
            OrganizationMembership.user_id == body.user_id,
            OrganizationMembership.status == "active",
        )
    )
    if not target_mem:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User is not an active member of this organization.",
        )

    cm = await db.scalar(
        select(CohortMembership).where(
            CohortMembership.cohort_id == cohort.id,
            CohortMembership.organization_membership_id == target_mem.id,
        )
    )
    if cm:
        if cm.removed_at is None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="User is already enrolled in this cohort.",
            )
        cm.removed_at = None
        cm.joined_at = datetime.now(timezone.utc)
    else:
        cm = CohortMembership(
            organization_id=organization.id,
            cohort_id=cohort.id,
            organization_membership_id=target_mem.id,
            joined_at=datetime.now(timezone.utc),
        )
        db.add(cm)

    await db.commit()
    await db.refresh(cm)

    await log_audit_event(
        db,
        action="cohort.member_added",
        entity_type="cohort",
        entity_id=str(cohort.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"user_id": body.user_id, "username": target_mem.user.username},
    )

    return CohortMemberResponse(
        membership_id=target_mem.id,
        cohort_membership_id=cm.id,
        user_id=target_mem.user.id,
        username=target_mem.user.username,
        email=target_mem.user.email,
        total_xp=target_mem.total_xp,
        joined_at=cm.joined_at,
    )


@router.delete("/{org_slug}/cohorts/{cohort_id}/members/{user_id}", response_model=MessageResponse)
async def remove_cohort_member(
    org_slug: str,
    cohort_id: int,
    user_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("cohorts.members.manage", "cohorts.manage")),
):
    """Remove a student from a cohort."""
    organization, _ = org_and_mem
    cohort = await db.scalar(
        select(Cohort).where(Cohort.id == cohort_id, Cohort.organization_id == organization.id)
    )
    if not cohort:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Cohort not found.")

    target_mem = await db.scalar(
        select(OrganizationMembership).where(
            OrganizationMembership.organization_id == organization.id,
            OrganizationMembership.user_id == user_id,
        )
    )
    if not target_mem:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Member not found in organization.")

    cm = await db.scalar(
        select(CohortMembership).where(
            CohortMembership.cohort_id == cohort.id,
            CohortMembership.organization_membership_id == target_mem.id,
            CohortMembership.removed_at.is_(None),
        )
    )
    if not cm:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Student is not active in this cohort.")

    cm.removed_at = datetime.now(timezone.utc)
    db.add(cm)
    await db.commit()

    await log_audit_event(
        db,
        action="cohort.member_removed",
        entity_type="cohort",
        entity_id=str(cohort.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"user_id": user_id},
    )

    return MessageResponse(detail="Member removed from cohort successfully.")


async def _ensure_cohort_membership(
    db: AsyncSession,
    organization_id: int,
    cohort_id: int,
    membership_id: int,
) -> CohortMembership:
    cm = await db.scalar(
        select(CohortMembership).where(
            CohortMembership.cohort_id == cohort_id,
            CohortMembership.organization_membership_id == membership_id,
        )
    )
    if cm:
        cm.removed_at = None
        cm.joined_at = datetime.now(timezone.utc)
        db.add(cm)
        return cm
    cm = CohortMembership(
        organization_id=organization_id,
        cohort_id=cohort_id,
        organization_membership_id=membership_id,
    )
    db.add(cm)
    return cm


@router.post("/{org_slug}/cohorts/{cohort_id}/apply", response_model=dict)
async def apply_to_cohort(
    org_slug: str,
    cohort_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_permission("portal.cohorts.view")),
):
    """Apply to enroll in an active cohort. Auto-enrolls or creates pending request per org settings."""
    organization, caller_mem = org_and_mem
    cohort = await db.scalar(
        select(Cohort).where(
            Cohort.id == cohort_id,
            Cohort.organization_id == organization.id,
            Cohort.status == "active",
        )
    )
    if not cohort:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Active cohort not found.")

    existing_cm = await db.scalar(
        select(CohortMembership).where(
            CohortMembership.cohort_id == cohort.id,
            CohortMembership.organization_membership_id == caller_mem.id,
            CohortMembership.removed_at.is_(None),
        )
    )
    if existing_cm:
        return {"enrollment_status": "enrolled", "detail": "Already enrolled in this cohort."}

    approval_mode = await SettingsService.get_effective_setting(db, organization.id, "cohorts.enrollment_approval_mode")
    if approval_mode == "automatic":
        await _ensure_cohort_membership(db, organization.id, cohort.id, caller_mem.id)
        existing_req = await db.scalar(
            select(CohortEnrollmentRequest).where(
                CohortEnrollmentRequest.cohort_id == cohort.id,
                CohortEnrollmentRequest.organization_membership_id == caller_mem.id,
            )
        )
        if existing_req:
            existing_req.status = "approved"
            existing_req.reviewed_at = datetime.now(timezone.utc)
            db.add(existing_req)
        await db.commit()
        await log_audit_event(
            db,
            action="cohort.auto_enrolled",
            entity_type="cohort",
            entity_id=str(cohort.id),
            actor_user_id=current_user.id,
            organization_id=organization.id,
            metadata={"user_id": current_user.id},
        )
        return {"enrollment_status": "enrolled", "detail": "Enrolled in cohort."}

    req = await db.scalar(
        select(CohortEnrollmentRequest).where(
            CohortEnrollmentRequest.cohort_id == cohort.id,
            CohortEnrollmentRequest.organization_membership_id == caller_mem.id,
        )
    )
    if req:
        if req.status == "pending":
            return {"enrollment_status": "pending", "detail": "Enrollment request is already pending approval."}
        req.status = "pending"
        req.reviewed_by = None
        req.reviewed_at = None
        db.add(req)
    else:
        req = CohortEnrollmentRequest(
            organization_id=organization.id,
            cohort_id=cohort.id,
            organization_membership_id=caller_mem.id,
            status="pending",
        )
        db.add(req)
    await db.commit()
    await log_audit_event(
        db,
        action="cohort.enrollment_requested",
        entity_type="cohort",
        entity_id=str(cohort.id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"user_id": current_user.id},
    )
    return {"enrollment_status": "pending", "detail": "Enrollment request submitted for approval."}


@router.get("/{org_slug}/cohort-enrollment-requests", response_model=list[CohortEnrollmentRequestResponse])
async def list_org_cohort_enrollment_requests(
    org_slug: str,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("cohorts.members.manage", "cohorts.manage")),
):
    """List all pending cohort enrollment requests across the organization."""
    organization, _ = org_and_mem
    rows = (
        await db.execute(
            select(CohortEnrollmentRequest, Cohort, OrganizationMembership, User)
            .join(Cohort, Cohort.id == CohortEnrollmentRequest.cohort_id)
            .join(OrganizationMembership, OrganizationMembership.id == CohortEnrollmentRequest.organization_membership_id)
            .join(User, User.id == OrganizationMembership.user_id)
            .where(
                CohortEnrollmentRequest.organization_id == organization.id,
                CohortEnrollmentRequest.status == "pending",
            )
            .order_by(CohortEnrollmentRequest.created_at.asc())
        )
    ).all()
    return [
        CohortEnrollmentRequestResponse(
            id=req.id,
            cohort_id=req.cohort_id,
            cohort_name=c.name,
            organization_membership_id=req.organization_membership_id,
            user_id=u.id,
            username=u.username,
            email=u.email,
            status=req.status,
            reviewed_by=req.reviewed_by,
            reviewed_at=req.reviewed_at,
            created_at=req.created_at,
        )
        for req, c, om, u in rows
    ]


@router.get("/{org_slug}/cohorts/{cohort_id}/requests", response_model=list[CohortEnrollmentRequestResponse])
async def list_cohort_enrollment_requests(
    org_slug: str,
    cohort_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("cohorts.members.manage", "cohorts.manage")),
):
    """List pending enrollment requests for a cohort."""
    organization, _ = org_and_mem
    rows = (
        await db.execute(
            select(CohortEnrollmentRequest, OrganizationMembership, User)
            .join(OrganizationMembership, OrganizationMembership.id == CohortEnrollmentRequest.organization_membership_id)
            .join(User, User.id == OrganizationMembership.user_id)
            .where(
                CohortEnrollmentRequest.organization_id == organization.id,
                CohortEnrollmentRequest.cohort_id == cohort_id,
                CohortEnrollmentRequest.status == "pending",
            )
            .order_by(CohortEnrollmentRequest.created_at.asc())
        )
    ).all()
    return [
        CohortEnrollmentRequestResponse(
            id=req.id,
            cohort_id=req.cohort_id,
            organization_membership_id=req.organization_membership_id,
            user_id=u.id,
            username=u.username,
            email=u.email,
            status=req.status,
            reviewed_by=req.reviewed_by,
            reviewed_at=req.reviewed_at,
            created_at=req.created_at,
        )
        for req, om, u in rows
    ]


@router.post("/{org_slug}/cohorts/{cohort_id}/requests/{request_id}/approve", response_model=MessageResponse)
async def approve_cohort_enrollment_request(
    org_slug: str,
    cohort_id: int,
    request_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("cohorts.members.manage", "cohorts.manage")),
):
    """Approve a pending cohort enrollment request and enroll the member."""
    organization, _ = org_and_mem
    req = await db.scalar(
        select(CohortEnrollmentRequest).where(
            CohortEnrollmentRequest.id == request_id,
            CohortEnrollmentRequest.cohort_id == cohort_id,
            CohortEnrollmentRequest.organization_id == organization.id,
        )
    )
    if not req:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Enrollment request not found.")
    req.status = "approved"
    req.reviewed_by = current_user.id
    req.reviewed_at = datetime.now(timezone.utc)
    db.add(req)
    await _ensure_cohort_membership(db, organization.id, cohort_id, req.organization_membership_id)
    await db.commit()
    await log_audit_event(
        db,
        action="cohort.enrollment_approved",
        entity_type="cohort",
        entity_id=str(cohort_id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"request_id": request_id, "membership_id": req.organization_membership_id},
    )
    return MessageResponse(detail="Enrollment request approved.")


@router.post("/{org_slug}/cohorts/{cohort_id}/requests/{request_id}/reject", response_model=MessageResponse)
async def reject_cohort_enrollment_request(
    org_slug: str,
    cohort_id: int,
    request_id: int,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("cohorts.members.manage", "cohorts.manage")),
):
    """Reject a pending cohort enrollment request."""
    organization, _ = org_and_mem
    req = await db.scalar(
        select(CohortEnrollmentRequest).where(
            CohortEnrollmentRequest.id == request_id,
            CohortEnrollmentRequest.cohort_id == cohort_id,
            CohortEnrollmentRequest.organization_id == organization.id,
        )
    )
    if not req:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Enrollment request not found.")
    req.status = "rejected"
    req.reviewed_by = current_user.id
    req.reviewed_at = datetime.now(timezone.utc)
    db.add(req)
    await db.commit()
    await log_audit_event(
        db,
        action="cohort.enrollment_rejected",
        entity_type="cohort",
        entity_id=str(cohort_id),
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"request_id": request_id, "membership_id": req.organization_membership_id},
    )
    return MessageResponse(detail="Enrollment request rejected.")

