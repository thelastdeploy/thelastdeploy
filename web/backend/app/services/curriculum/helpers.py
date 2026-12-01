# web/backend/app/services/curriculum/helpers.py

from sqlalchemy import distinct, func, select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models import (
    Lab,
    LabProgress,
    LearningPath,
    Module,
    Organization,
    OrganizationMembership,
    Section,
    SectionProgress,
)

ACTIVE_MODULE_STATUSES = ("verified", "published")
VERIFIED_MODULE_STATUSES = ("verified", "verified_inactive")


def is_module_active(status: str | None) -> bool:
    return status in ACTIVE_MODULE_STATUSES


def is_module_verified(status: str | None) -> bool:
    return status in VERIFIED_MODULE_STATUSES


def compose_module_status(is_verified: bool, is_active: bool) -> str:
    if is_verified:
        return "verified" if is_active else "verified_inactive"
    return "published" if is_active else "published_inactive"


async def get_organizations_using_content(
    db: AsyncSession,
    lab_id: str | None = None,
    section_id: str | None = None,
) -> set[int]:
    """
    Determine the set of organization IDs that use a given content entity (lab or section).
    An organization uses content if:
    1. It directly owns the lab or section.
    2. Any module owned by the organization contains the section or lab.
    3. Any learning path belonging to the organization contains a module with that section or lab.
    4. For TLD official core content: the platform organization always uses it.
    """
    using_org_ids: set[int] = set()

    containing_section_ids: set[str] = set()
    if section_id:
        containing_section_ids.add(section_id)
        sec = await db.scalar(select(Section).where(Section.id == section_id))
        if sec:
            using_org_ids.add(sec.owner_organization_id)
    if lab_id:
        lab = await db.scalar(select(Lab).where(Lab.id == lab_id))
        if lab:
            using_org_ids.add(lab.owner_organization_id)
        sec_rows = (
            await db.scalars(select(Section.id).where(Section.labs.contains([lab_id])))
        ).all()
        containing_section_ids.update(sec_rows)

    containing_module_ids: set[str] = set()
    if containing_section_ids:
        mod_rows = (
            await db.execute(select(Module.id, Module.owner_organization_id, Module.sections))
        ).all()
        for mid, owner_id, secs in mod_rows:
            if secs and any(sid in secs for sid in containing_section_ids):
                containing_module_ids.add(mid)
                using_org_ids.add(owner_id)

    if containing_module_ids:
        lp_rows = (
            await db.execute(select(LearningPath.organization_id, LearningPath.modules))
        ).all()
        for org_id, lp_mods in lp_rows:
            if lp_mods and any(mid in lp_mods for mid in containing_module_ids):
                using_org_ids.add(org_id)

    plat_org = await db.scalar(
        select(Organization).where((Organization.type == "platform") | (Organization.slug == "tld"))
    )
    if plat_org:
        if lab_id:
            lab_owner = await db.scalar(select(Lab.owner_organization_id).where(Lab.id == lab_id))
            if lab_owner == plat_org.id:
                using_org_ids.add(plat_org.id)
        elif section_id:
            sec_owner = await db.scalar(select(Section.owner_organization_id).where(Section.id == section_id))
            if sec_owner == plat_org.id:
                using_org_ids.add(plat_org.id)

    return using_org_ids


async def check_and_track_module_completion(user_id: int, module_id: str, db: AsyncSession) -> bool:
    """Check if all sections and labs of a module are completed for a user."""
    if not user_id or not module_id:
        return False

    module = await db.scalar(select(Module).where(Module.id == module_id))
    if not module:
        return False

    section_ids = module.sections or []
    if not section_ids:
        return False

    sec_rows = (await db.execute(select(Section).where(Section.id.in_(section_ids)))).scalars().all()
    all_lab_ids = [lid for s in sec_rows for lid in (s.labs or [])]

    user_mems = (
        await db.scalars(
            select(OrganizationMembership.id).where(
                OrganizationMembership.user_id == user_id,
                OrganizationMembership.status != "removed",
            )
        )
    ).all()
    if not user_mems:
        return False

    completed_sec_count = (
        await db.scalar(
            select(func.count(distinct(SectionProgress.section_id))).where(
                SectionProgress.organization_membership_id.in_(user_mems),
                SectionProgress.section_id.in_(section_ids),
            )
        )
    ) or 0

    if completed_sec_count < len(section_ids):
        return False

    if all_lab_ids:
        completed_lab_count = (
            await db.scalar(
                select(func.count(distinct(LabProgress.lab_id))).where(
                    LabProgress.organization_membership_id.in_(user_mems),
                    LabProgress.lab_id.in_(all_lab_ids),
                )
            )
        ) or 0
        if completed_lab_count < len(all_lab_ids):
            return False

    return True

