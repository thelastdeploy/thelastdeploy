# web/backend/app/analytics/csv_exports.py

import csv
import io
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models import (
    Lab,
    LabProgress,
    Organization,
    OrganizationMembership,
    Section,
    SectionProgress,
    User,
)


class CsvAnalyticsExports:
    """CSV export generators for organization and platform analytics."""

    @classmethod
    async def export_learners_csv(cls, db: AsyncSession, org: Organization) -> str:
        learners = await cls.get_learners_analytics(db, org)
        output = io.StringIO()
        writer = csv.writer(output)
        writer.writerow([
            "User ID", "Username", "Email", "Role", "Joined At",
            "Verified XP", "Unverified XP", "Total XP",
            "Completed Labs", "Completed Sections", "Last Active At", "Cohorts",
        ])
        for l in learners:
            writer.writerow([
                l.user_id, l.username, l.email, l.role,
                l.joined_at.isoformat() if l.joined_at else "",
                l.verified_xp, l.unverified_xp, l.total_xp,
                l.completed_labs_count, l.completed_sections_count,
                l.last_active_at.isoformat() if l.last_active_at else "",
                "; ".join(l.cohorts),
            ])
        return output.getvalue()

    @classmethod
    async def export_activity_csv(cls, db: AsyncSession, org: Organization) -> str:
        lab_q = (
            select(LabProgress, User.username, User.id)
            .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
            .join(User, User.id == OrganizationMembership.user_id)
            .where(OrganizationMembership.organization_id == org.id)
            .order_by(LabProgress.created_at.desc())
        )
        lab_rows = (await db.execute(lab_q)).all()

        sec_q = (
            select(SectionProgress, User.username, User.id)
            .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
            .join(User, User.id == OrganizationMembership.user_id)
            .where(OrganizationMembership.organization_id == org.id)
            .order_by(SectionProgress.created_at.desc())
        )
        sec_rows = (await db.execute(sec_q)).all()

        labs = (await db.execute(select(Lab.id, Lab.title))).all()
        lab_map = {l[0]: l[1] for l in labs}
        secs = (await db.execute(select(Section.id, Section.title))).all()
        sec_map = {s[0]: s[1] for s in secs}

        events = []
        for lp, u_name, u_id in lab_rows:
            events.append({
                "date": lp.created_at, "type": "lab", "item_id": lp.lab_id,
                "title": lab_map.get(lp.lab_id, lp.lab_id),
                "user_id": u_id, "username": u_name, "xp": lp.xp_awarded,
            })
        for sp, u_name, u_id in sec_rows:
            events.append({
                "date": sp.created_at, "type": "section", "item_id": sp.section_id,
                "title": sec_map.get(sp.section_id, sp.section_id),
                "user_id": u_id, "username": u_name, "xp": sp.xp_awarded,
            })
        events.sort(key=lambda x: x["date"], reverse=True)

        output = io.StringIO()
        writer = csv.writer(output)
        writer.writerow(["Completion Date", "Type", "Item ID", "Title", "User ID", "Username", "XP Awarded"])
        for ev in events:
            writer.writerow([
                ev["date"].isoformat(), ev["type"], ev["item_id"],
                ev["title"], ev["user_id"], ev["username"], ev["xp"],
            ])
        return output.getvalue()

    @classmethod
    async def export_cohorts_csv(cls, db: AsyncSession, org: Organization) -> str:
        cohorts = await cls.get_organization_cohorts(db, org)
        output = io.StringIO()
        writer = csv.writer(output)
        writer.writerow([
            "Cohort ID", "Cohort Name", "Status", "Starts At", "Ends At",
            "Member Count", "Learners Started", "Completed Labs",
            "Completed Sections", "Total Verified XP", "Total Unverified XP",
        ])
        for c in cohorts:
            writer.writerow([
                c.cohort_id, c.name, c.status,
                c.starts_at.isoformat() if c.starts_at else "",
                c.ends_at.isoformat() if c.ends_at else "",
                c.member_count, c.learners_started, c.completed_labs,
                c.completed_sections, c.total_verified_xp, c.total_unverified_xp,
            ])
        return output.getvalue()

    @classmethod
    async def export_content_csv(cls, db: AsyncSession, org: Organization) -> str:
        content = await cls.get_content_analytics(db, org)
        output = io.StringIO()
        writer = csv.writer(output)
        writer.writerow(["Item Type", "ID", "Title", "Status", "Ownership", "Completions Count", "Distinct Learners"])
        for item_type, items in (
            ("module", content.most_completed_modules),
            ("section", content.most_completed_sections),
            ("lab", content.most_completed_labs),
        ):
            for item in items:
                writer.writerow([
                    item_type, item.id, item.title, item.status,
                    "TLD-Owned" if item.is_tld_owned else "Org-Owned",
                    item.completions_count, item.distinct_learners_count,
                ])
        return output.getvalue()

    @classmethod
    async def export_platform_orgs_csv(cls, db: AsyncSession) -> str:
        orgs = await cls.get_platform_organizations(db)
        output = io.StringIO()
        writer = csv.writer(output)
        writer.writerow([
            "Organization ID", "Name", "Slug", "Type", "Status", "Created At",
            "Member Count", "Cohort Count", "Lab Completions",
            "Total Verified XP", "Total Unverified XP",
        ])
        for o in orgs:
            writer.writerow([
                o.organization_id, o.name, o.slug, o.type, o.status,
                o.created_at.isoformat(), o.member_count, o.cohort_count,
                o.lab_completions_count, o.total_verified_xp, o.total_unverified_xp,
            ])
        return output.getvalue()

