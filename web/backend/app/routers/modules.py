# web/backend/app/routers/modules.py

from fastapi import APIRouter, Depends, HTTPException, status, BackgroundTasks, Request
from fastapi.responses import Response
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from app.core import (
    get_db,
    get_current_user,
    get_optional_user,
    is_user_maintainer,
    is_user_platform_admin,
)
from app.models import Lab, LabProgress, Module, Section, SectionProgress, User, Organization, OrganizationMembership
from app.schemas import (
    CompleteSectionResponse,
    LabDetail, LabSchema,
    ModuleListResponse, ModuleListItem,
    ModuleDetail, ModuleSummary,
    SectionSchema,
    VerifyModulePayload, RejectModulePayload,
    ModuleExportResponse,
)
from app.services import (
    check_and_track_module_completion,
    get_or_create_platform_membership,
    get_organizations_using_content,
    recalculate_membership_xp,
)
from app.services.curriculum.catalog import (
    author_info as _author_info,
    export_module_for_pull_service,
    get_visible_org_ids as _get_visible_org_ids,
    resolve_learner_module_scope as _resolve_learner_module_scope,
)
from app.services.curriculum.helpers import (
    ACTIVE_MODULE_STATUSES,
    VERIFIED_MODULE_STATUSES,
    is_module_active,
    is_module_verified,
)
from app.services.curriculum.verification import (
    reject_module_submission,
    verify_module_submission,
)
from app.services.xp import calculate_module_total_xp as _total_xp

router = APIRouter()


# ---------------------------------------------------------------------------
# GET /modules
# ---------------------------------------------------------------------------

@router.get("/modules", response_model=ModuleListResponse)
async def list_modules(
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_db),
    current_user: User | None = Depends(get_optional_user),
):
    # Cache-Control: public list is stable; authenticated responses are user-specific
    if current_user:
        response.headers["Cache-Control"] = "private, max-age=0, must-revalidate"
    else:
        response.headers["Cache-Control"] = "public, max-age=30, stale-while-revalidate=120"

    visible_org_ids = await _get_visible_org_ids(request, db, current_user)
    allow_unverified, allowed_mod_ids = await _resolve_learner_module_scope(db, current_user, visible_org_ids)
    if allowed_mod_ids is not None and not allowed_mod_ids:
        return ModuleListResponse(modules=[])

    # 1. Retrieve completed section IDs for the current user
    completed_section_ids: set[str] = set()
    if current_user:
        user_mems = (await db.scalars(
            select(OrganizationMembership.id).where(
                OrganizationMembership.user_id == current_user.id,
                OrganizationMembership.status != "removed",
            )
        )).all()
        if user_mems:
            sp_result = await db.scalars(
                select(SectionProgress.section_id).where(
                    SectionProgress.organization_membership_id.in_(user_mems)
                )
            )
            completed_section_ids = set(sp_result.all())

    # 2. Query Module table columns
    stmt = select(
        Module.id,
        Module.title,
        Module.description,
        Module.topic,
        Module.difficulty,
        Module.estimated_minutes,
        Module.total_xp,
        Module.sections,
        Module.version,
        Module.author_id,
        Module.status,
    ).where(
        Module.status.in_(ACTIVE_MODULE_STATUSES),
        Module.owner_organization_id.in_(visible_org_ids),
    )
    if not allow_unverified:
        stmt = stmt.where(Module.status == "verified")
    if allowed_mod_ids is not None:
        stmt = stmt.where(Module.id.in_(allowed_mod_ids))
    result = await db.execute(stmt)
    rows = result.all()

    # 3. Collect author_ids that are non-null and batch-load those users
    author_ids = {row.author_id for row in rows if row.author_id is not None}
    author_map: dict[int, User] = {}
    if author_ids:
        au_result = await db.execute(select(User).where(User.id.in_(author_ids)))
        author_map = {u.id: u for u in au_result.scalars().all()}

    # 4. Build ModuleListItem list
    items = []
    for row in rows:
        author = author_map.get(row.author_id) if row.author_id else None
        sections_list = row.sections or []
        completed_count = len([sid for sid in sections_list if sid in completed_section_ids])
        items.append(ModuleListItem(
            id=row.id,
            title=row.title,
            description=row.description,
            topic=row.topic,
            difficulty=row.difficulty,
            estimated_minutes=row.estimated_minutes,
            total_xp=row.total_xp,
            total_sections=len(sections_list),
            completed_sections=completed_count,
            version=row.version,
            author=_author_info(author),
            status=row.status,
            is_official_verified=is_module_verified(row.status),
            is_active=is_module_active(row.status),
        ))

    return ModuleListResponse(modules=items)



# ---------------------------------------------------------------------------
# GET /modules/all/full — bulk details (sections + labs + progress)
# ---------------------------------------------------------------------------

@router.get("/modules/all/full", response_model=list[ModuleDetail])
async def get_all_modules_full(
    request: Request,
    response: Response,
    exclude_content: bool = True,
    db: AsyncSession = Depends(get_db),
    current_user: User | None = Depends(get_optional_user),
):
    if current_user:
        response.headers["Cache-Control"] = "private, max-age=0, must-revalidate"
    else:
        response.headers["Cache-Control"] = "public, max-age=30, stale-while-revalidate=120"

    from sqlalchemy.orm import selectinload

    visible_org_ids = await _get_visible_org_ids(request, db, current_user)
    allow_unverified, allowed_mod_ids = await _resolve_learner_module_scope(db, current_user, visible_org_ids)
    if allowed_mod_ids is not None and not allowed_mod_ids:
        return []

    # 1. Eagerly load all visible modules
    stmt = (
        select(Module)
        .where(
            Module.status.in_(ACTIVE_MODULE_STATUSES),
            Module.owner_organization_id.in_(visible_org_ids),
        )
        .options(selectinload(Module.author))
    )
    if not allow_unverified:
        stmt = stmt.where(Module.status == "verified")
    if allowed_mod_ids is not None:
        stmt = stmt.where(Module.id.in_(allowed_mod_ids))
    result = await db.execute(stmt)
    modules = result.scalars().all()

    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))
    allowed_content_orgs = set(visible_org_ids)
    if platform_org_id:
        allowed_content_orgs.add(platform_org_id)

    # 2. Batch load all referenced sections and labs (scoped to allowed orgs)
    all_sec_ids = [sid for m in modules for sid in (m.sections or [])]
    sec_map: dict[str, Section] = {}
    if all_sec_ids:
        sec_rows = (await db.execute(
            select(Section)
            .where(Section.id.in_(all_sec_ids), Section.owner_organization_id.in_(allowed_content_orgs))
        )).scalars().all()
        # Prefer org-owned section over platform section if same ID exists
        sec_map = {s.id: s for s in sorted(sec_rows, key=lambda s: 1 if s.owner_organization_id == platform_org_id else 2)}

    all_lab_ids = [lid for s in sec_map.values() for lid in (s.labs or [])]
    lab_map: dict[str, Lab] = {}
    if all_lab_ids:
        lab_rows = (await db.execute(
            select(Lab)
            .where(Lab.id.in_(all_lab_ids), Lab.owner_organization_id.in_(allowed_content_orgs))
        )).scalars().all()
        # Prefer org-owned lab over platform lab if same ID exists
        lab_map = {l.id: l for l in sorted(lab_rows, key=lambda l: 1 if l.owner_organization_id == platform_org_id else 2)}

    # 3. Retrieve user's lab and section progress globally
    lab_progress_map = {}
    completed_section_ids = set()

    if current_user:
        # Get all memberships for the current user
        user_mems = (await db.scalars(
            select(OrganizationMembership.id).where(
                OrganizationMembership.user_id == current_user.id,
                OrganizationMembership.status != "removed",
            )
        )).all()

        if user_mems:
            lp_result = await db.execute(
                select(LabProgress).where(LabProgress.organization_membership_id.in_(user_mems))
            )
            for p in lp_result.scalars().all():
                lab_progress_map[p.lab_id] = p

            sp_result = await db.execute(
                select(SectionProgress.section_id).where(
                    SectionProgress.organization_membership_id.in_(user_mems)
                )
            )
            completed_section_ids = {row[0] for row in sp_result.fetchall()}

    # 4. Build ModuleDetail list
    items = []
    for m in modules:
        sec_ids = m.sections or []
        sections_for_mod = [sec_map[sid] for sid in sec_ids if sid in sec_map]
        section_schemas = []
        for s_idx, s in enumerate(sections_for_mod):
            lab_ids = s.labs or []
            labs_for_sec = [lab_map[lid] for lid in lab_ids if lid in lab_map]
            lab_schemas = [
                LabSchema(
                    id=lab.id,
                    title=lab.title,
                    order=l_idx + 1,
                    xp=lab.xp,
                    estimated_minutes=lab.estimated_minutes,
                    environment_profile=lab.environment_profile,
                    seed_commands=lab.seed_commands,
                    completed=lab.id in lab_progress_map,
                    xp_awarded=lab_progress_map[lab.id].xp_awarded if lab.id in lab_progress_map else 0,
                    version=lab.version,
                )
                for l_idx, lab in enumerate(labs_for_sec)
            ]
            section_schemas.append(SectionSchema(
                id=s.id,
                title=s.title,
                order=s_idx + 1,
                xp=s.xp,
                content=None if exclude_content else s.content,
                labs=lab_schemas,
                section_completed=s.id in completed_section_ids,
                version=s.version,
            ))

        all_labs = [lab_map[lid] for s in sections_for_mod for lid in (s.labs or []) if lid in lab_map]
        items.append(ModuleDetail(
            id=m.id,
            title=m.title,
            description=m.description,
            topic=m.topic,
            difficulty=m.difficulty,
            estimated_minutes=m.estimated_minutes,
            shared_seed=m.shared_seed or [],
            total_xp=_total_xp(sections_for_mod, all_labs),
            total_sections=len(sec_ids),
            sections=section_schemas,
            version=m.version,
            author=_author_info(m.author),
            status=m.status,
            is_official_verified=is_module_verified(m.status),
            is_active=is_module_active(m.status),
        ))

    return items


# ---------------------------------------------------------------------------
# GET /modules/:id/full — sections + labs + progress (frontend)
# ---------------------------------------------------------------------------

@router.get("/modules/{module_id}/full", response_model=ModuleDetail)
async def get_module_full(
    request: Request,
    module_id: str,
    background_tasks: BackgroundTasks,
    db: AsyncSession = Depends(get_db),
    current_user: User | None = Depends(get_optional_user),
):
    from sqlalchemy.orm import selectinload

    visible_org_ids = await _get_visible_org_ids(request, db, current_user)
    allow_unverified, allowed_mod_ids = await _resolve_learner_module_scope(db, current_user, visible_org_ids)
    if allowed_mod_ids is not None and module_id not in allowed_mod_ids:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Module is restricted to enrolled cohorts.")

    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))
    allowed_content_orgs = set(visible_org_ids)
    if platform_org_id:
        allowed_content_orgs.add(platform_org_id)

    stmt = (
        select(Module)
        .options(selectinload(Module.author))
        .where(
            Module.id == module_id,
            Module.owner_organization_id.in_(visible_org_ids),
            Module.status.in_(ACTIVE_MODULE_STATUSES),
        )
    )
    if not allow_unverified:
        stmt = stmt.where(Module.status == "verified")
    result = await db.execute(stmt)
    module = result.scalar_one_or_none()
    if not module:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Module not found")

    sec_ids = module.sections or []
    sec_map: dict[str, Section] = {}
    sections: list[Section] = []
    if sec_ids:
        sec_rows = (await db.execute(
            select(Section)
            .where(Section.id.in_(sec_ids), Section.owner_organization_id.in_(allowed_content_orgs))
        )).scalars().all()
        sec_map = {s.id: s for s in sorted(sec_rows, key=lambda s: 1 if s.owner_organization_id == platform_org_id else 2)}
        sections = [sec_map[sid] for sid in sec_ids if sid in sec_map]

    all_lab_ids = [lid for s in sections for lid in (s.labs or [])]
    lab_map: dict[str, Lab] = {}
    if all_lab_ids:
        lab_rows = (await db.execute(
            select(Lab)
            .where(Lab.id.in_(all_lab_ids), Lab.owner_organization_id.in_(allowed_content_orgs))
        )).scalars().all()
        lab_map = {l.id: l for l in sorted(lab_rows, key=lambda l: 1 if l.owner_organization_id == platform_org_id else 2)}

    lab_progress_map: dict[str, LabProgress] = {}
    completed_section_ids: set[str] = set()

    if current_user:
        # Get all memberships for the current user
        user_mems = (await db.scalars(
            select(OrganizationMembership.id).where(
                OrganizationMembership.user_id == current_user.id,
                OrganizationMembership.status != "removed",
            )
        )).all()

        if user_mems:
            lp_stmt = select(LabProgress).where(
                LabProgress.organization_membership_id.in_(user_mems),
                LabProgress.lab_id.in_(all_lab_ids) if all_lab_ids else True,
            )
            sp_stmt = select(SectionProgress.section_id).where(
                SectionProgress.organization_membership_id.in_(user_mems),
                SectionProgress.section_id.in_(sec_ids) if sec_ids else True,
            )
            lp_result = await db.execute(lp_stmt)
            sp_result = await db.execute(sp_stmt)
            for p in lp_result.scalars().all():
                lab_progress_map[p.lab_id] = p
            completed_section_ids = {row[0] for row in sp_result.fetchall()}

    section_schemas = []
    for s_idx, s in enumerate(sections):
        lab_ids = s.labs or []
        section_labs = [lab_map[lid] for lid in lab_ids if lid in lab_map]
        lab_schemas = [
            LabSchema(
                id=lab.id,
                title=lab.title,
                order=l_idx + 1,
                xp=lab.xp,
                estimated_minutes=lab.estimated_minutes,
                environment_profile=lab.environment_profile,
                seed_commands=lab.seed_commands,
                completed=lab.id in lab_progress_map,
                xp_awarded=lab_progress_map[lab.id].xp_awarded if lab.id in lab_progress_map else 0,
                version=lab.version,
            )
            for l_idx, lab in enumerate(section_labs)
        ]
        section_schemas.append(SectionSchema(
            id=s.id,
            title=s.title,
            order=s_idx + 1,
            xp=s.xp,
            content=s.content,
            labs=lab_schemas,
            section_completed=s.id in completed_section_ids,
            version=s.version,
        ))

    all_labs = [lab_map[lid] for s in sections for lid in (s.labs or []) if lid in lab_map]

    return ModuleDetail(
        id=module.id,
        title=module.title,
        description=module.description,
        topic=module.topic,
        difficulty=module.difficulty,
        estimated_minutes=module.estimated_minutes,
        shared_seed=module.shared_seed or [],
        total_xp=0 if not is_module_verified(module.status) else _total_xp(sections, all_labs),
        total_sections=len(sections),
        sections=section_schemas,
        version=module.version,
        author=_author_info(module.author),
        status=module.status,
        is_official_verified=is_module_verified(module.status),
        is_active=is_module_active(module.status),
    )


# ---------------------------------------------------------------------------
# GET /modules/:id — lightweight summary (tld sync -m)
# ---------------------------------------------------------------------------

@router.get("/modules/{module_id}", response_model=ModuleSummary)
async def get_module_summary(
    request: Request,
    module_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User | None = Depends(get_optional_user),
):
    from sqlalchemy.orm import selectinload
    visible_org_ids = await _get_visible_org_ids(request, db, current_user)
    allow_unverified, allowed_mod_ids = await _resolve_learner_module_scope(db, current_user, visible_org_ids)
    if allowed_mod_ids is not None and module_id not in allowed_mod_ids:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Module is restricted to enrolled cohorts.")

    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))
    allowed_content_orgs = set(visible_org_ids)
    if platform_org_id:
        allowed_content_orgs.add(platform_org_id)

    stmt = (
        select(Module)
        .options(selectinload(Module.author))
        .where(
            Module.id == module_id,
            Module.owner_organization_id.in_(visible_org_ids),
            Module.status.in_(ACTIVE_MODULE_STATUSES),
        )
    )
    if not allow_unverified:
        stmt = stmt.where(Module.status == "verified")
    result = await db.execute(stmt)
    module = result.scalar_one_or_none()
    if not module:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Module not found")

    sec_ids = module.sections or []
    sections: list[Section] = []
    if sec_ids:
        sec_rows = (await db.execute(
            select(Section)
            .where(Section.id.in_(sec_ids), Section.owner_organization_id.in_(allowed_content_orgs))
        )).scalars().all()
        sec_map = {s.id: s for s in sorted(sec_rows, key=lambda s: 1 if s.owner_organization_id == platform_org_id else 2)}
        sections = [sec_map[sid] for sid in sec_ids if sid in sec_map]

    all_lab_ids = [lid for s in sections for lid in (s.labs or [])]
    labs: list[Lab] = []
    if all_lab_ids:
        lab_rows = (await db.execute(
            select(Lab)
            .where(Lab.id.in_(all_lab_ids), Lab.owner_organization_id.in_(allowed_content_orgs))
        )).scalars().all()
        lab_map = {l.id: l for l in sorted(lab_rows, key=lambda l: 1 if l.owner_organization_id == platform_org_id else 2)}
        labs = [lab_map[lid] for lid in all_lab_ids if lid in lab_map]

    return ModuleSummary(
        id=module.id,
        title=module.title,
        description=module.description,
        topic=module.topic,
        difficulty=module.difficulty,
        estimated_minutes=module.estimated_minutes,
        shared_seed=module.shared_seed or [],
        total_xp=0 if not is_module_verified(module.status) else _total_xp(sections, labs),
        total_sections=len(sections),
        version=module.version,
        author=_author_info(module.author),
        status=module.status,
        is_official_verified=is_module_verified(module.status),
        is_active=is_module_active(module.status),
    )


# ---------------------------------------------------------------------------
# GET /modules/:id/export — export official verified module for contributor pull
# ---------------------------------------------------------------------------

@router.get("/modules/{module_id}/export", response_model=ModuleExportResponse)
async def export_module_for_pull(
    module_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Export a public, verified TLD official curriculum module for local customization (tld pull).
    Enforces that only public verified modules owned by the TLD platform organization can be pulled.
    """
    return await export_module_for_pull_service(module_id, db)


@router.patch("/modules/{module_id}/verify", response_model=dict)
@router.post("/modules/{module_id}/verify", response_model=dict)
async def verify_module(
    module_id: str,
    background_tasks: BackgroundTasks,
    payload: VerifyModulePayload | None = None,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return await verify_module_submission(module_id, background_tasks, payload, db, current_user)


@router.patch("/modules/{module_id}/reject", response_model=dict)
async def reject_module(
    module_id: str,
    payload: RejectModulePayload,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return await reject_module_submission(module_id, payload, db, current_user)


# ---------------------------------------------------------------------------
# POST /modules/:id/sections/:id/complete — reading sections
# ---------------------------------------------------------------------------

@router.post(
    "/modules/{module_id}/sections/{section_id}/complete",
    response_model=CompleteSectionResponse,
)
@router.post(
    "/sections/{section_id}/complete",
    response_model=CompleteSectionResponse,
)
async def complete_reading_section(
    section_id: str,
    module_id: str | None = None,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if module_id:
        result = await db.execute(select(Module).where(Module.id == module_id))
        module = result.scalar_one_or_none()
        if not module:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Module not found")

    sec_result = await db.execute(select(Section).where(Section.id == section_id))
    section = sec_result.scalar_one_or_none()
    if not section:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Section not found")

    # Get all active memberships for user
    user_mems = (await db.scalars(
        select(OrganizationMembership).where(
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.status != "removed",
        )
    )).all()
    if not user_mems:
        default_mem = await get_or_create_platform_membership(current_user.id, db)
        await db.flush()
        user_mems = [default_mem]

    mem_ids = [m.id for m in user_mems]

    # For lab sections — verify all required labs are completed before allowing section completion
    lab_ids = section.labs or []
    if lab_ids:
        completed_labs = await db.execute(
            select(LabProgress.lab_id).where(
                LabProgress.organization_membership_id.in_(mem_ids),
                LabProgress.lab_id.in_(lab_ids),
            )
        )
        completed_lab_ids = {row[0] for row in completed_labs.fetchall()}
        if not set(lab_ids).issubset(completed_lab_ids):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot complete section: all required labs in this section must be completed first",
            )

    # Determine which organizations use this section entity
    using_org_ids = await get_organizations_using_content(db, section_id=section_id)
    if not using_org_ids:
        using_org_ids.add(section.owner_organization_id)

    # Filter user's memberships to only those in organizations using this section
    eligible_memberships = [m for m in user_mems if m.organization_id in using_org_ids]
    if not eligible_memberships:
        plat_org = await db.scalar(
            select(Organization).where((Organization.type == "platform") | (Organization.slug == "tld"))
        )
        if plat_org and plat_org.id in using_org_ids:
            default_mem = await get_or_create_platform_membership(current_user.id, db)
            await db.flush()
            eligible_memberships = [default_mem]

    any_new_completion = False
    xp = section.xp

    for m in eligible_memberships:
        existing = await db.scalar(
            select(SectionProgress.id).where(
                SectionProgress.organization_membership_id == m.id,
                SectionProgress.section_id == section_id,
            )
        )
        if not existing:
            db.add(SectionProgress(
                organization_membership_id=m.id,
                section_id=section_id,
                xp_awarded=xp,
            ))
            any_new_completion = True

    await db.flush()

    # Recalculate verified and unverified XP for all eligible memberships
    for m in eligible_memberships:
        await recalculate_membership_xp(m.id, db)

    await db.commit()

    if module_id:
        await check_and_track_module_completion(current_user.id, module_id, db)

    reported_total_xp = eligible_memberships[0].total_xp if eligible_memberships else 0
    return CompleteSectionResponse(xp_awarded=xp if any_new_completion else 0, total_xp=reported_total_xp)


# ---------------------------------------------------------------------------
# GET /labs/:id — for tld sync -l
# ---------------------------------------------------------------------------

@router.get("/labs/{lab_id}", response_model=LabDetail)
async def get_lab(
    request: Request,
    lab_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User | None = Depends(get_optional_user),
):
    visible_org_ids = await _get_visible_org_ids(request, db, current_user)
    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))
    allowed_content_orgs = set(visible_org_ids)
    if platform_org_id:
        allowed_content_orgs.add(platform_org_id)

    result = await db.execute(
        select(Lab).where(
            Lab.id == lab_id,
            Lab.owner_organization_id.in_(allowed_content_orgs),
        )
    )
    lab = result.scalar_one_or_none()
    if not lab:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lab not found")

    sec = (await db.execute(select(Section).where(Section.labs.contains([lab.id])))).scalars().first()
    sec_id = sec.id if sec else ""
    mod = (await db.execute(select(Module).where(Module.sections.contains([sec_id])))).scalars().first() if sec_id else None
    mod_id = mod.id if mod else ""

    return LabDetail(
        id=lab.id,
        module_id=mod_id,
        section_id=sec_id,
        data=LabSchema(
            id=lab.id,
            title=lab.title,
            order=1,
            xp=lab.xp,
            estimated_minutes=lab.estimated_minutes,
            environment_profile=lab.environment_profile,
            seed_commands=lab.seed_commands,
            version=lab.version,
        ),
    )