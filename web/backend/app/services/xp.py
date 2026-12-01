# web/backend/app/services/xp.py

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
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
from app.services.curriculum.helpers import VERIFIED_MODULE_STATUSES


def calculate_module_total_xp(sections: list[Section], labs: list[Lab]) -> int:
    """Total XP = sum of all section.xp (reading) + sum of all lab.xp."""
    return sum(s.xp for s in sections) + sum(l.xp for l in labs)


async def recalculate_membership_xp(
    membership_id: int,
    db: AsyncSession,
) -> tuple[int, int]:
    """
    Recalculate verified total_xp and unverified_xp for an organization membership.
    total_xp = sum of xp_awarded for labs and sections belonging to VERIFIED modules.
    unverified_xp = sum of xp_awarded for labs and sections belonging only to UNVERIFIED modules.
    Atomically updates the OrganizationMembership row and returns (total_xp, unverified_xp).
    """
    mem = await db.scalar(
        select(OrganizationMembership).where(OrganizationMembership.id == membership_id)
    )
    if not mem:
        return 0, 0

    org_id = mem.organization_id
    plat_org_id = await db.scalar(
        select(Organization.id).where((Organization.type == "platform") | (Organization.slug == "tld"))
    )

    target_orgs = [org_id]
    if plat_org_id and plat_org_id not in target_orgs:
        target_orgs.append(plat_org_id)

    verified_mods = (
        await db.execute(
            select(Module.sections).where(
                Module.owner_organization_id.in_(target_orgs),
                Module.status.in_(VERIFIED_MODULE_STATUSES),
            )
        )
    ).all()

    verified_section_ids: set[str] = {s for (secs,) in verified_mods if secs for s in secs}

    verified_lab_ids: set[str] = set()
    if verified_section_ids:
        sec_rows = (
            await db.execute(select(Section.labs).where(Section.id.in_(verified_section_ids)))
        ).all()
        verified_lab_ids = {l for (labs,) in sec_rows if labs for l in labs}

    lab_progress_rows = (
        await db.execute(
            select(LabProgress.lab_id, LabProgress.xp_awarded).where(
                LabProgress.organization_membership_id == mem.id
            )
        )
    ).all()

    verified_xp = 0
    unverified_xp = 0

    for lid, xp in lab_progress_rows:
        if lid in verified_lab_ids:
            verified_xp += xp
        else:
            unverified_xp += xp

    sec_progress_rows = (
        await db.execute(
            select(SectionProgress.section_id, SectionProgress.xp_awarded).where(
                SectionProgress.organization_membership_id == mem.id
            )
        )
    ).all()

    for sid, xp in sec_progress_rows:
        if sid in verified_section_ids:
            verified_xp += xp
        else:
            unverified_xp += xp

    mem.total_xp = verified_xp
    mem.unverified_xp = unverified_xp
    db.add(mem)
    await db.flush()

    return verified_xp, unverified_xp


async def recalculate_and_update_user_xp(
    user: User,
    db: AsyncSession,
    organization_id: int | None = None,
) -> tuple[int, int]:
    """Recalculate verified total_xp and unverified_xp across memberships for a user."""
    stmt = select(OrganizationMembership).where(
        OrganizationMembership.user_id == user.id,
        OrganizationMembership.status != "removed",
    )
    if organization_id is not None:
        stmt = stmt.where(OrganizationMembership.organization_id == organization_id)

    memberships = (await db.scalars(stmt)).all()
    primary_tot = 0
    primary_unv = 0
    for mem in memberships:
        tot, unv = await recalculate_membership_xp(mem.id, db)
        if organization_id is None or mem.organization_id == organization_id:
            primary_tot = tot
            primary_unv = unv

    await db.commit()
    return primary_tot, primary_unv
