# web/backend/app/analytics/platform_reporting.py

from datetime import datetime
from sqlalchemy import Date, cast, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.analytics.date_utils import fill_date_series, resolve_date_range
from app.analytics.schemas import (
    PlatformOrgSummaryItem,
    PlatformOverviewAnalyticsResponse,
    PlatformTrendsAnalyticsResponse,
)
from app.models import (
    Cohort,
    LabProgress,
    LearningPath,
    Module,
    Organization,
    OrganizationMembership,
    SectionProgress,
    User,
)


class PlatformAnalyticsReporting:
    """Platform-wide analytics queries for operators."""

    @staticmethod
    async def get_platform_overview(db: AsyncSession) -> PlatformOverviewAnalyticsResponse:
        total_users = await db.scalar(select(func.count(User.id))) or 0
        total_orgs = await db.scalar(select(func.count(Organization.id))) or 0
        total_mems = await db.scalar(
            select(func.count(OrganizationMembership.id)).where(OrganizationMembership.status != "removed")
        ) or 0
        total_cohorts = await db.scalar(select(func.count(Cohort.id))) or 0
        total_paths = await db.scalar(select(func.count(LearningPath.id))) or 0

        mods = (await db.execute(select(Module.id, Module.status))).all()
        total_modules = len(mods)
        total_ver_mods = sum(1 for m in mods if m.status == "verified")
        total_unver_mods = total_modules - total_ver_mods

        total_lab_comps = await db.scalar(select(func.count(LabProgress.id))) or 0
        total_sec_comps = await db.scalar(select(func.count(SectionProgress.id))) or 0

        xp_row = (
            await db.execute(
                select(
                    func.coalesce(func.sum(OrganizationMembership.total_xp), 0),
                    func.coalesce(func.sum(OrganizationMembership.unverified_xp), 0),
                ).where(OrganizationMembership.status == "active")
            )
        ).first()
        total_ver_xp = int(xp_row[0]) if xp_row else 0
        total_unver_xp = int(xp_row[1]) if xp_row else 0

        return PlatformOverviewAnalyticsResponse(
            total_users=total_users,
            total_organizations=total_orgs,
            total_memberships=total_mems,
            total_cohorts=total_cohorts,
            total_learning_paths=total_paths,
            total_modules=total_modules,
            total_verified_modules=total_ver_mods,
            total_unverified_modules=total_unver_mods,
            total_lab_completions=total_lab_comps,
            total_section_completions=total_sec_comps,
            total_verified_xp=total_ver_xp,
            total_unverified_xp=total_unver_xp,
        )

    @staticmethod
    async def get_platform_trends(
        db: AsyncSession,
        period: str = "30d",
        start_date: datetime | None = None,
        end_date: datetime | None = None,
    ) -> PlatformTrendsAnalyticsResponse:
        s_dt, e_dt = resolve_date_range(period, start_date, end_date)

        async def _daily_counts(model_cls) -> dict[str, int]:
            q = select(cast(model_cls.created_at, Date), func.count(model_cls.id))
            if s_dt:
                q = q.where(model_cls.created_at >= s_dt)
            if e_dt:
                q = q.where(model_cls.created_at <= e_dt)
            q = q.group_by(cast(model_cls.created_at, Date)).order_by(cast(model_cls.created_at, Date).asc())
            rows = (await db.execute(q)).all()
            return {r[0].isoformat(): int(r[1]) for r in rows if r[0]}

        u_map = await _daily_counts(User)
        o_map = await _daily_counts(Organization)
        l_map = await _daily_counts(LabProgress)
        s_map = await _daily_counts(SectionProgress)

        return PlatformTrendsAnalyticsResponse(
            period=period,
            start_date=s_dt.isoformat() if s_dt else None,
            end_date=e_dt.isoformat() if e_dt else None,
            user_registrations=fill_date_series(u_map, s_dt, e_dt),
            organization_growth=fill_date_series(o_map, s_dt, e_dt),
            lab_completions=fill_date_series(l_map, s_dt, e_dt),
            section_completions=fill_date_series(s_map, s_dt, e_dt),
        )

    @staticmethod
    async def get_platform_organizations(db: AsyncSession) -> list[PlatformOrgSummaryItem]:
        orgs = (
            await db.execute(select(Organization).order_by(Organization.created_at.desc()))
        ).scalars().all()

        results: list[PlatformOrgSummaryItem] = []
        for o in orgs:
            mem_count = await db.scalar(
                select(func.count(OrganizationMembership.id)).where(
                    OrganizationMembership.organization_id == o.id,
                    OrganizationMembership.status != "removed",
                )
            ) or 0

            cohort_count = await db.scalar(
                select(func.count(Cohort.id)).where(Cohort.organization_id == o.id)
            ) or 0

            lab_comps = await db.scalar(
                select(func.count(LabProgress.id))
                .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                .where(OrganizationMembership.organization_id == o.id)
            ) or 0

            xp_row = (
                await db.execute(
                    select(
                        func.coalesce(func.sum(OrganizationMembership.total_xp), 0),
                        func.coalesce(func.sum(OrganizationMembership.unverified_xp), 0),
                    ).where(
                        OrganizationMembership.organization_id == o.id,
                        OrganizationMembership.status == "active",
                    )
                )
            ).first()
            ver_xp = int(xp_row[0]) if xp_row else 0
            unver_xp = int(xp_row[1]) if xp_row else 0

            results.append(
                PlatformOrgSummaryItem(
                    organization_id=o.id,
                    name=o.name,
                    slug=o.slug,
                    type=o.type,
                    status=o.status,
                    created_at=o.created_at,
                    member_count=mem_count,
                    cohort_count=cohort_count,
                    lab_completions_count=lab_comps,
                    total_verified_xp=ver_xp,
                    total_unverified_xp=unver_xp,
                )
            )

        return results

