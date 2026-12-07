# web/backend/app/services/curriculum/catalog.py

import json
import os
from fastapi import HTTPException, Request, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import has_org_permission, has_platform_permission, is_user_platform_admin
from app.hashing import compute_lab_hash, compute_module_hash, compute_section_hash
from app.models import (
    Cohort,
    CohortMembership,
    Lab,
    LearningPath,
    Module,
    Organization,
    OrganizationMembership,
    Section,
    User,
)
from app.schemas import (
    AuthorInfo,
    LabExportItem,
    ModuleExportResponse,
    SectionExportItem,
)

OFFICIAL_AUTHOR = AuthorInfo(name="The Last Deploy", is_official=True)


def author_info(author: User | None) -> AuthorInfo:
    """Return an AuthorInfo from a resolved author ORM object (or None for official)."""
    if author is None:
        return OFFICIAL_AUTHOR
    return AuthorInfo(name=author.username, is_official=False)


async def get_visible_org_ids(request: Request, db: AsyncSession, current_user: User | None) -> list[int]:
    """
    Return the organization IDs whose content is visible in the current request.
    In a tenant workspace, returns ONLY that organization ID (no platform leakage).
    In the platform workspace (no tenant header), returns the platform organization ID.
    """
    org_slug = request.headers.get("x-organization-slug") or request.headers.get("x-organization")
    org_id_hdr = request.headers.get("x-organization-id")

    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))

    target_org_id = None
    if org_slug:
        matched_id = await db.scalar(select(Organization.id).where(Organization.slug == org_slug.strip()))
        if matched_id:
            target_org_id = matched_id
    elif org_id_hdr:
        try:
            target_id = int(org_id_hdr)
            exists = await db.scalar(select(Organization.id).where(Organization.id == target_id))
            if exists:
                target_org_id = target_id
        except (ValueError, TypeError):
            pass
    elif current_user:
        primary_membership = (
            await db.execute(
                select(OrganizationMembership.organization_id)
                .join(Organization, Organization.id == OrganizationMembership.organization_id)
                .where(
                    OrganizationMembership.user_id == current_user.id,
                    OrganizationMembership.status == "active",
                    Organization.type != "platform",
                )
                .order_by(OrganizationMembership.created_at.asc())
            )
        ).scalars().first()
        if primary_membership:
            target_org_id = primary_membership

    if target_org_id and target_org_id != platform_org_id:
        is_authorized = False
        if current_user:
            has_mem = await db.scalar(
                select(OrganizationMembership.id).where(
                    OrganizationMembership.organization_id == target_org_id,
                    OrganizationMembership.user_id == current_user.id,
                    OrganizationMembership.status == "active",
                )
            )
            if has_mem:
                is_authorized = True
            elif (
                await is_user_platform_admin(current_user, db)
                or await has_platform_permission(current_user, "platform.organizations.manage", db)
            ):
                is_authorized = True
        if is_authorized:
            return [target_org_id]
        return [platform_org_id] if platform_org_id else []

    if target_org_id:
        return [target_org_id]

    return [platform_org_id] if platform_org_id else []


async def resolve_learner_module_scope(
    db: AsyncSession,
    current_user: User | None,
    visible_org_ids: list[int],
) -> tuple[bool, set[str] | None]:
    """
    Enforce portal.modules.view and content.learner_scope for non-platform orgs.
    Returns (show_unverified, allowed_module_ids_or_none).
    Platform orgs ('tld') remain publicly readable without portal.*.view.
    """
    if not visible_org_ids:
        return True, None

    org = await db.scalar(select(Organization).where(Organization.id == visible_org_ids[0]))
    if not org or org.type == "platform":
        return True, None

    from app.settings.service import SettingsService

    if not current_user:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Authentication required.")

    is_admin = await is_user_platform_admin(current_user, db) or await has_platform_permission(
        current_user, "platform.organizations.manage", db
    )
    caller_mem = await db.scalar(
        select(OrganizationMembership).where(
            OrganizationMembership.organization_id == org.id,
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.status == "active",
        )
    )
    if not is_admin and not await has_org_permission(caller_mem, "portal.modules.view", current_user, db):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Requires 'portal.modules.view' permission.",
        )

    show_unverified = await SettingsService.get_effective_setting(db, org.id, "content.show_unverified")
    allow_unverified = show_unverified is not False

    learner_scope = await SettingsService.get_effective_setting(db, org.id, "content.learner_scope")
    if learner_scope == "enrolled_cohorts" and not is_admin:
        if not caller_mem:
            return allow_unverified, set()
        lp_rows = (
            await db.scalars(
                select(Cohort.learning_paths)
                .join(CohortMembership, CohortMembership.cohort_id == Cohort.id)
                .where(
                    CohortMembership.organization_membership_id == caller_mem.id,
                    CohortMembership.removed_at.is_(None),
                    Cohort.organization_id == org.id,
                    Cohort.status == "active",
                )
            )
        ).all()
        lp_ids = {int(pid) for row in lp_rows if isinstance(row, list) for pid in row if str(pid).isdigit()}
        if not lp_ids:
            return allow_unverified, set()
        mod_lists = (
            await db.scalars(
                select(LearningPath.modules).where(
                    LearningPath.organization_id == org.id,
                    LearningPath.status == "active",
                    LearningPath.id.in_(lp_ids),
                )
            )
        ).all()
        allowed_mods = {str(mid) for mlist in mod_lists if isinstance(mlist, list) for mid in mlist}
        return allow_unverified, allowed_mods

    return allow_unverified, None


async def export_module_for_pull_service(module_id: str, db: AsyncSession) -> ModuleExportResponse:
    """Export a public, verified TLD official curriculum module for local customization (tld pull)."""
    platform_org = await db.scalar(
        select(Organization).where((Organization.type == "platform") | (Organization.slug == "tld"))
    )
    if not platform_org:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail="Platform organization not configured.")

    module = (await db.execute(select(Module).where(Module.id == module_id))).scalar_one_or_none()
    if not module:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=f"Module '{module_id}' not found.")

    if module.owner_organization_id != platform_org.id or module.status != "verified":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Only official verified TLD curriculum modules can be pulled for customization.",
        )

    sec_ids = module.sections or []
    sections: list[Section] = []
    if sec_ids:
        sec_rows = (await db.execute(select(Section).where(Section.id.in_(sec_ids)))).scalars().all()
        sec_map = {s.id: s for s in sec_rows}
        sections = [sec_map[sid] for sid in sec_ids if sid in sec_map]

    all_lab_ids = [lid for s in sections for lid in (s.labs or [])]
    lab_map: dict[str, Lab] = {}
    if all_lab_ids:
        lab_rows = (await db.execute(select(Lab).where(Lab.id.in_(all_lab_ids)))).scalars().all()
        lab_map = {l.id: l for l in lab_rows}

    challenges_dir = os.getenv("CHALLENGES_DIR", "/challenges")
    mod_disk_path = os.path.join(challenges_dir, module.id)

    raw_mod_yaml = None
    if os.path.isdir(mod_disk_path):
        m_yaml_path = os.path.join(mod_disk_path, "module.yaml")
        if os.path.exists(m_yaml_path):
            with open(m_yaml_path, "r", encoding="utf-8") as f:
                raw_mod_yaml = f.read()

    if not raw_mod_yaml:
        raw_mod_yaml = (
            f"id: {module.id}\n"
            f'title: "{module.title}"\n'
            f'description: "{module.description or ""}"\n'
            f"topic: {module.topic or 'general'}\n"
            f"difficulty: {module.difficulty or 'beginner'}\n"
            f"estimated_minutes: {module.estimated_minutes or 30}\n"
        )

    mod_hash = compute_module_hash(raw_mod_yaml)

    section_exports = []
    for s_idx, s in enumerate(sections):
        sec_disk_path = os.path.join(mod_disk_path, "sections", s.id)
        raw_sec_yaml = None
        content_md = s.content

        if os.path.isdir(sec_disk_path):
            s_yaml_path = os.path.join(sec_disk_path, "section.yaml")
            if os.path.exists(s_yaml_path):
                with open(s_yaml_path, "r", encoding="utf-8") as f:
                    raw_sec_yaml = f.read()
            c_md_path = os.path.join(sec_disk_path, "content.md")
            if os.path.exists(c_md_path):
                with open(c_md_path, "r", encoding="utf-8") as f:
                    content_md = f.read()

        if not raw_sec_yaml:
            raw_sec_yaml = f'id: {s.id}\ntitle: "{s.title}"\norder: {s_idx + 1}\nxp: {s.xp}\n'
        sec_hash = compute_section_hash(raw_sec_yaml, content_md)

        lab_exports = []
        for l_idx, lid in enumerate(s.labs or []):
            lab = lab_map.get(lid)
            if not lab:
                continue

            lab_disk_path = os.path.join(sec_disk_path, "labs", lab.id)
            raw_lab_yaml = None
            cleanup_sh = None
            val_script = lab.validator_script
            is_py_val = False

            if os.path.isdir(lab_disk_path):
                l_yaml_path = os.path.join(lab_disk_path, "lab.yaml")
                if os.path.exists(l_yaml_path):
                    with open(l_yaml_path, "r", encoding="utf-8") as f:
                        raw_lab_yaml = f.read()
                clean_path = os.path.join(lab_disk_path, "cleanup.sh")
                if os.path.exists(clean_path):
                    with open(clean_path, "r", encoding="utf-8") as f:
                        cleanup_sh = f.read()
                val_path = os.path.join(lab_disk_path, "validator.sh")
                if os.path.exists(val_path):
                    with open(val_path, "r", encoding="utf-8") as f:
                        val_script = f.read()
                else:
                    val_py_path = os.path.join(lab_disk_path, "validator.py")
                    if os.path.exists(val_py_path):
                        with open(val_py_path, "r", encoding="utf-8") as f:
                            val_script = f.read()
                            is_py_val = True

            if not raw_lab_yaml:
                seed_list_str = ""
                if lab.seed_commands:
                    try:
                        cmds = json.loads(lab.seed_commands) if isinstance(lab.seed_commands, str) else lab.seed_commands
                        if cmds:
                            seed_list_str = "\nseed_commands:\n" + "\n".join(f'  - "{c}"' for c in cmds)
                    except Exception:
                        pass
                raw_lab_yaml = (
                    f"id: {lab.id}\n"
                    f'title: "{lab.title}"\n'
                    f"order: {l_idx + 1}\n"
                    f"xp: {lab.xp}\n"
                    f"estimated_minutes: {lab.estimated_minutes or 10}\n"
                    f"environment:\n"
                    f"  profile: {lab.environment_profile}{seed_list_str}\n"
                )
            lab_hash = compute_lab_hash(
                raw_lab_yaml,
                cleanup_sh,
                val_script if not is_py_val else None,
                val_script if is_py_val else None,
            )

            seed_cmds = []
            if lab.seed_commands:
                try:
                    seed_cmds = json.loads(lab.seed_commands) if isinstance(lab.seed_commands, str) and lab.seed_commands.startswith("[") else []
                except Exception:
                    pass

            lab_exports.append(LabExportItem(
                id=lab.id,
                title=lab.title,
                order=l_idx + 1,
                estimated_minutes=lab.estimated_minutes,
                environment_profile=lab.environment_profile,
                seed_commands=seed_cmds,
                validator_script=val_script,
                cleanup_script=cleanup_sh,
                raw_lab_yaml=raw_lab_yaml,
                is_python_validator=is_py_val,
                content_hash=lab_hash,
            ))

        section_exports.append(SectionExportItem(
            id=s.id,
            title=s.title,
            order=s_idx + 1,
            content=content_md,
            raw_section_yaml=raw_sec_yaml,
            content_hash=sec_hash,
            labs=lab_exports,
        ))

    return ModuleExportResponse(
        id=module.id,
        title=module.title,
        description=module.description,
        topic=module.topic,
        difficulty=module.difficulty,
        estimated_minutes=module.estimated_minutes,
        raw_module_yaml=raw_mod_yaml,
        content_hash=mod_hash,
        owner_organization_id=module.owner_organization_id,
        is_official_verified=True,
        sections=section_exports,
    )

