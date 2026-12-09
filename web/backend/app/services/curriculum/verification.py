# web/backend/app/services/curriculum/verification.py

from fastapi import BackgroundTasks, HTTPException, Request, status
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import has_org_permission, is_user_platform_admin
from app.models import (
    Lab,
    LabProgress,
    Module,
    Organization,
    OrganizationMembership,
    Section,
    SectionProgress,
    User,
)
from app.onboarding.service import extract_subdomain_org_slug
from app.schemas import RejectModulePayload, VerifyModulePayload
from app.services.audit import log_audit_event
from app.services.curriculum.helpers import compose_module_status, is_module_active, is_module_verified
from app.services.xp import calculate_module_total_xp, recalculate_membership_xp


async def _require_module_verifier(module: Module, current_user: User, db: AsyncSession) -> None:
    if await is_user_platform_admin(current_user, db):
        return
    mem = await db.scalar(
        select(OrganizationMembership).where(
            OrganizationMembership.organization_id == module.owner_organization_id,
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.status == "active",
        )
    )
    if not mem or not await has_org_permission(mem, "content.verify", current_user, db):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Missing required permission: 'content.verify' for this module",
        )


async def _resolve_target_module(module_id: str, request: Request | None, db: AsyncSession) -> Module:
    stmt = select(Module).where(Module.id == module_id)
    if request is not None:
        org_slug = request.headers.get("x-organization-slug") or request.headers.get("x-organization")
        org_id_hdr = request.headers.get("x-organization-id")
        if not org_slug and not org_id_hdr:
            host = request.headers.get("x-forwarded-host") or request.headers.get("host") or ""
            org_slug = extract_subdomain_org_slug(host)
        if org_slug:
            org_id = await db.scalar(select(Organization.id).where(Organization.slug == org_slug.strip()))
            if org_id is not None:
                stmt = stmt.where(Module.owner_organization_id == org_id)
        elif org_id_hdr:
            try:
                stmt = stmt.where(Module.owner_organization_id == int(org_id_hdr))
            except (ValueError, TypeError):
                raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Invalid X-Organization-Id header")

    rows = (await db.execute(stmt)).scalars().all()
    if not rows:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Module not found")
    if len(rows) > 1:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Multiple organizations own this module ID; specify X-Organization-Slug.",
        )
    return rows[0]


async def verify_module_submission(
    module_id: str,
    background_tasks: BackgroundTasks,
    payload: VerifyModulePayload | None,
    db: AsyncSession,
    current_user: User,
    request: Request | None = None,
) -> dict:
    module = await _resolve_target_module(module_id, request, db)

    await _require_module_verifier(module, current_user, db)

    owner_org_id = module.owner_organization_id
    org_mem_ids = select(OrganizationMembership.id).where(OrganizationMembership.organization_id == owner_org_id)

    total_xp = 0
    if payload and payload.sections:
        for s_input in payload.sections:
            total_xp += s_input.xp
            await db.execute(
                update(Section)
                .where(Section.id == s_input.id, Section.owner_organization_id == owner_org_id)
                .values(xp=s_input.xp)
            )
            await db.execute(
                update(SectionProgress)
                .where(
                    SectionProgress.section_id == s_input.id,
                    SectionProgress.organization_membership_id.in_(org_mem_ids),
                )
                .values(xp_awarded=s_input.xp)
            )
            for l_input in s_input.labs:
                total_xp += l_input.xp
                await db.execute(
                    update(Lab)
                    .where(Lab.id == l_input.id, Lab.owner_organization_id == owner_org_id)
                    .values(xp=l_input.xp)
                )
                await db.execute(
                    update(LabProgress)
                    .where(
                        LabProgress.lab_id == l_input.id,
                        LabProgress.organization_membership_id.in_(org_mem_ids),
                    )
                    .values(xp_awarded=l_input.xp)
                )
    else:
        sec_ids = module.sections or []
        sections_found: list[Section] = []
        if sec_ids:
            sec_rows = (
                await db.execute(
                    select(Section).where(
                        Section.id.in_(sec_ids),
                        Section.owner_organization_id == owner_org_id,
                    )
                )
            ).scalars().all()
            sec_map = {s.id: s for s in sec_rows}
            sections_found = [sec_map[sid] for sid in sec_ids if sid in sec_map]
        all_lab_ids = [lid for s in sections_found for lid in (s.labs or [])]
        labs_found: list[Lab] = []
        if all_lab_ids:
            labs_found = (
                await db.execute(
                    select(Lab).where(
                        Lab.id.in_(all_lab_ids),
                        Lab.owner_organization_id == owner_org_id,
                    )
                )
            ).scalars().all()
        total_xp = calculate_module_total_xp(sections_found, labs_found)

    module.total_xp = total_xp
    module.status = compose_module_status(is_verified=True, is_active=is_module_active(module.status))
    db.add(module)
    await db.flush()

    sec_ids = module.sections or []
    sections: list[Section] = []
    if sec_ids:
        sec_rows = (await db.execute(select(Section).where(Section.id.in_(sec_ids)))).scalars().all()
        sec_map = {s.id: s for s in sec_rows}
        sections = [sec_map[sid] for sid in sec_ids if sid in sec_map]

    all_lab_ids = [lid for s in sections for lid in (s.labs or [])]
    labs: list[Lab] = []
    if all_lab_ids:
        labs = (await db.execute(select(Lab).where(Lab.id.in_(all_lab_ids)))).scalars().all()
    lab_map = {l.id: l for l in labs}

    affected_mem_ids: set[int] = set()
    if all_lab_ids:
        affected_mem_ids.update(
            (await db.scalars(select(LabProgress.organization_membership_id).where(LabProgress.lab_id.in_(all_lab_ids)))).all()
        )
    if sec_ids:
        affected_mem_ids.update(
            (await db.scalars(select(SectionProgress.organization_membership_id).where(SectionProgress.section_id.in_(sec_ids)))).all()
        )

    for mid in affected_mem_ids:
        await recalculate_membership_xp(mid, db)

    await db.commit()

    from app.routers.builder import build_github_challenge_files, push_to_github_task

    sections_data = [
        {
            "id": sec.id,
            "title": sec.title,
            "order": s_idx + 1,
            "xp": sec.xp,
            "content": sec.content,
            "labs": [
                {
                    "id": lab.id,
                    "title": lab.title,
                    "xp": lab.xp,
                    "estimated_minutes": lab.estimated_minutes,
                    "seed_commands": lab.seed_commands,
                    "validator_script": lab.validator_script,
                    "version": lab.version or 1,
                }
                for lab in [lab_map[lid] for lid in (sec.labs or []) if lid in lab_map]
            ],
        }
        for s_idx, sec in enumerate(sections)
    ]
    github_files = build_github_challenge_files(
        module_id=module.id,
        title=module.title,
        description=module.description,
        topic=module.topic,
        difficulty=module.difficulty,
        estimated_minutes=module.estimated_minutes,
        tags=[],
        sections=sections_data,
        is_verified=True,
        version=module.version or 1,
    )
    background_tasks.add_task(
        push_to_github_task,
        module_id,
        github_files,
        f"chore(challenge): verify and update XP grading for {module_id}",
    )

    return {"detail": f"Module '{module_id}' is now officially verified."}


async def reject_module_submission(
    module_id: str,
    payload: RejectModulePayload,
    db: AsyncSession,
    current_user: User,
    request: Request | None = None,
) -> dict:
    module = await _resolve_target_module(module_id, request, db)

    await _require_module_verifier(module, current_user, db)

    if is_module_verified(module.status):
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Cannot reject an already verified module.")

    module.status = "draft"
    db.add(module)
    await db.commit()

    await log_audit_event(
        db,
        action="module.rejected",
        entity_type="module",
        entity_id=module.id,
        actor_user_id=current_user.id,
        organization_id=module.owner_organization_id,
        metadata={"id": module.id, "reason": payload.reason},
    )

    return {"detail": f"Module '{module.title}' submission rejected."}

