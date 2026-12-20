# web/backend/app/analytics/org_reporting.py

import statistics
from datetime import datetime, timedelta, timezone
from typing import Any
from sqlalchemy import Date, and_, cast, func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.analytics.date_utils import fill_date_series, fill_xp_series, resolve_date_range
from app.analytics.schemas import (
    ActivityTrendPoint,
    AnalyticsOverviewResponse,
    AnalyticsTrendsResponse,
    CohortAnalyticsItem,
    CohortDetailAnalyticsResponse,
    CohortLearnerProgressItem,
    CohortXpSummary,
    ContentAnalyticsResponse,
    ContentItemMetric,
    DifficultyMetric,
    LearnerAnalyticsItem,
    LearnerCompletedLabItem,
    LearnerCompletedSectionItem,
    LearnerDetailAnalyticsResponse,
    LearnerModuleProgressItem,
    PathAnalyticsItem,
    PathDetailAnalyticsResponse,
    PathModuleDetailItem,
    TopicMetric,
    XpAnalyticsResponse,
    XpRangeDistribution,
)
from app.models import (
    Cohort,
    CohortMembership,
    Lab,
    LabProgress,
    LearningPath,
    Module,
    Organization,
    OrganizationMembership,
    Role,
    Section,
    SectionProgress,
    User,
)
from app.services.curriculum.helpers import VERIFIED_MODULE_STATUSES, is_module_verified


def _calc_delta_pct(current: int, previous: int) -> float | None:
    """Compute percentage change from previous to current period."""
    if previous <= 0:
        return 100.0 if current > 0 else 0.0
    return round(((current - previous) / previous) * 100.0, 1)


async def _count_active_members_between(
    db: AsyncSession,
    org_id: int,
    start_dt: datetime | None,
    end_dt: datetime | None = None,
) -> int:
    """Count distinct active org members with lab or section progress in [start_dt, end_dt]."""
    lab_q = (
        select(LabProgress.organization_membership_id.label("mid"))
        .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
        .where(
            OrganizationMembership.organization_id == org_id,
            OrganizationMembership.status == "active",
        )
    )
    sec_q = (
        select(SectionProgress.organization_membership_id.label("mid"))
        .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
        .where(
            OrganizationMembership.organization_id == org_id,
            OrganizationMembership.status == "active",
        )
    )
    if start_dt:
        lab_q = lab_q.where(LabProgress.created_at >= start_dt)
        sec_q = sec_q.where(SectionProgress.created_at >= start_dt)
    if end_dt:
        lab_q = lab_q.where(LabProgress.created_at <= end_dt)
        sec_q = sec_q.where(SectionProgress.created_at <= end_dt)
    union_sub = lab_q.union(sec_q).subquery()
    return await db.scalar(select(func.count(func.distinct(union_sub.c.mid)))) or 0


class OrgAnalyticsReporting:
    """Organization-scoped analytics queries."""

    @staticmethod
    async def get_organization_overview(
        db: AsyncSession,
        org: Organization,
        period: str = "30d",
        start_date: datetime | None = None,
        end_date: datetime | None = None,
    ) -> AnalyticsOverviewResponse:
        total_members = await db.scalar(
            select(func.count(OrganizationMembership.id)).where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status == "active",
            )
        ) or 0

        total_learners = await db.scalar(
            select(func.count(func.distinct(OrganizationMembership.id)))
            .join(Role, Role.id == OrganizationMembership.role_id)
            .where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status == "active",
                Role.slug == "learner",
            )
        ) or 0

        total_cohorts = await db.scalar(
            select(func.count(Cohort.id)).where(Cohort.organization_id == org.id)
        ) or 0

        total_paths = await db.scalar(
            select(func.count(LearningPath.id)).where(LearningPath.organization_id == org.id)
        ) or 0

        avail_mods = (
            await db.execute(
                select(Module.id, Module.status).where(
                    or_(Module.status.in_(VERIFIED_MODULE_STATUSES), Module.owner_organization_id == org.id)
                )
            )
        ).all()
        total_modules_available = len(avail_mods)
        total_verified_modules = sum(1 for m in avail_mods if is_module_verified(m.status))
        total_unverified_modules = total_modules_available - total_verified_modules

        total_completed_labs = await db.scalar(
            select(func.count(LabProgress.id))
            .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        ) or 0

        total_completed_sections = await db.scalar(
            select(func.count(SectionProgress.id))
            .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        ) or 0

        xp_row = (
            await db.execute(
                select(
                    func.coalesce(func.sum(OrganizationMembership.total_xp), 0),
                    func.coalesce(func.sum(OrganizationMembership.unverified_xp), 0),
                ).where(
                    OrganizationMembership.organization_id == org.id,
                    OrganizationMembership.status == "active",
                )
            )
        ).first()
        total_verified_xp = int(xp_row[0]) if xp_row else 0
        total_unverified_xp = int(xp_row[1]) if xp_row else 0

        lab_learner_ids = select(OrganizationMembership.id).join(
            LabProgress, LabProgress.organization_membership_id == OrganizationMembership.id
        ).where(
            OrganizationMembership.organization_id == org.id,
            OrganizationMembership.status == "active",
        )
        sec_learner_ids = select(OrganizationMembership.id).join(
            SectionProgress, SectionProgress.organization_membership_id == OrganizationMembership.id
        ).where(
            OrganizationMembership.organization_id == org.id,
            OrganizationMembership.status == "active",
        )
        started_union = lab_learner_ids.union(sec_learner_ids).subquery()

        learners_started = await db.scalar(
            select(func.count(func.distinct(OrganizationMembership.id)))
            .join(Role, Role.id == OrganizationMembership.role_id)
            .where(
                OrganizationMembership.id.in_(select(started_union.c.id)),
                Role.slug == "learner",
            )
        ) or 0

        learners_completed_lab = await db.scalar(
            select(func.count(func.distinct(OrganizationMembership.id)))
            .join(Role, Role.id == OrganizationMembership.role_id)
            .join(LabProgress, LabProgress.organization_membership_id == OrganizationMembership.id)
            .where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status == "active",
                Role.slug == "learner",
            )
        ) or 0

        learners_not_started = max(0, total_learners - learners_started)

        now = datetime.now(timezone.utc)
        dau = await _count_active_members_between(db, org.id, now - timedelta(days=1), now)
        wau = await _count_active_members_between(db, org.id, now - timedelta(days=7), now)
        mau = await _count_active_members_between(db, org.id, now - timedelta(days=30), now)
        stickiness_pct = round((dau / mau) * 100.0, 1) if mau > 0 else 0.0

        active_14d = await _count_active_members_between(db, org.id, now - timedelta(days=14), now)
        inactive_learners_14d = max(0, total_members - active_14d)

        # Full module completions: distinct active members who completed all labs of at least 1 available module
        avail_mod_full = (
            await db.execute(
                select(Module.id, Module.sections).where(
                    or_(Module.status.in_(VERIFIED_MODULE_STATUSES), Module.owner_organization_id == org.id)
                )
            )
        ).all()
        sec_labs_rows = (
            await db.execute(
                select(Section.id, Section.labs).where(
                    or_(Section.owner_organization_id == org.id, Section.owner_organization_id == 1)
                )
            )
        ).all()
        sec_labs_map = {r[0]: (r[1] or []) for r in sec_labs_rows}
        member_labs_rows = (
            await db.execute(
                select(LabProgress.organization_membership_id, LabProgress.lab_id)
                .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                .where(
                    OrganizationMembership.organization_id == org.id,
                    OrganizationMembership.status == "active",
                )
            )
        ).all()
        member_lab_sets: dict[int, set[str]] = {}
        for mid, lid in member_labs_rows:
            member_lab_sets.setdefault(mid, set()).add(lid)

        completed_mod_members: set[int] = set()
        for _, m_secs in avail_mod_full:
            m_labs = {lid for sid in (m_secs or []) for lid in sec_labs_map.get(sid, [])}
            if not m_labs:
                continue
            for mid, done_labs in member_lab_sets.items():
                if m_labs.issubset(done_labs):
                    completed_mod_members.add(mid)
        learners_completed_module = len(completed_mod_members)

        # Period metrics & period-over-period deltas
        s_dt, e_dt = resolve_date_range(period, start_date, end_date)
        active_learners_in_period = await _count_active_members_between(db, org.id, s_dt, e_dt)

        async def _period_counts(p_start: datetime | None, p_end: datetime | None) -> tuple[int, int, int]:
            lq = (
                select(func.count(LabProgress.id), func.coalesce(func.sum(LabProgress.xp_awarded), 0))
                .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                .where(OrganizationMembership.organization_id == org.id)
            )
            sq = (
                select(func.coalesce(func.sum(SectionProgress.xp_awarded), 0))
                .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
                .where(OrganizationMembership.organization_id == org.id)
            )
            mq = (
                select(func.count(OrganizationMembership.id))
                .where(
                    OrganizationMembership.organization_id == org.id,
                    OrganizationMembership.status != "removed",
                )
            )
            if p_start:
                lq = lq.where(LabProgress.created_at >= p_start)
                sq = sq.where(SectionProgress.created_at >= p_start)
                mq = mq.where(OrganizationMembership.joined_at >= p_start)
            if p_end:
                lq = lq.where(LabProgress.created_at <= p_end)
                sq = sq.where(SectionProgress.created_at <= p_end)
                mq = mq.where(OrganizationMembership.joined_at <= p_end)
            l_row = (await db.execute(lq)).first()
            s_xp = await db.scalar(sq) or 0
            m_cnt = await db.scalar(mq) or 0
            return (int(l_row[0]) if l_row else 0, int(m_cnt), int((l_row[1] if l_row else 0) + s_xp))

        lab_in_p, new_in_p, xp_in_p = await _period_counts(s_dt, e_dt)
        lab_delta: float | None = None
        new_delta: float | None = None
        xp_delta: float | None = None
        if s_dt and e_dt:
            span = e_dt - s_dt
            prev_labs, prev_new, prev_xp = await _period_counts(s_dt - span, s_dt)
            lab_delta = _calc_delta_pct(lab_in_p, prev_labs)
            new_delta = _calc_delta_pct(new_in_p, prev_new)
            xp_delta = _calc_delta_pct(xp_in_p, prev_xp)

        return AnalyticsOverviewResponse(
            organization_id=org.id,
            organization_slug=org.slug,
            organization_name=org.name,
            total_members=total_members,
            total_learners=total_learners,
            total_cohorts=total_cohorts,
            total_learning_paths=total_paths,
            total_modules_available=total_modules_available,
            total_verified_modules=total_verified_modules,
            total_unverified_modules=total_unverified_modules,
            total_completed_labs=total_completed_labs,
            total_completed_sections=total_completed_sections,
            total_verified_xp=total_verified_xp,
            total_unverified_xp=total_unverified_xp,
            learners_started=learners_started,
            learners_completed_lab=learners_completed_lab,
            learners_not_started=learners_not_started,
            learners_completed_module=learners_completed_module,
            dau=dau,
            wau=wau,
            mau=mau,
            stickiness_pct=stickiness_pct,
            active_learners_in_period=active_learners_in_period,
            inactive_learners_14d=inactive_learners_14d,
            lab_completions_in_period=lab_in_p,
            lab_completions_delta_pct=lab_delta,
            new_learners_in_period=new_in_p,
            new_learners_delta_pct=new_delta,
            xp_earned_in_period=xp_in_p,
            xp_earned_delta_pct=xp_delta,
        )

    @staticmethod
    async def get_organization_trends(
        db: AsyncSession,
        org: Organization,
        period: str = "30d",
        start_date: datetime | None = None,
        end_date: datetime | None = None,
    ) -> AnalyticsTrendsResponse:
        s_dt, e_dt = resolve_date_range(period, start_date, end_date)

        lab_q = (
            select(cast(LabProgress.created_at, Date), func.count(LabProgress.id))
            .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        )
        if s_dt:
            lab_q = lab_q.where(LabProgress.created_at >= s_dt)
        if e_dt:
            lab_q = lab_q.where(LabProgress.created_at <= e_dt)
        lab_q = lab_q.group_by(cast(LabProgress.created_at, Date)).order_by(cast(LabProgress.created_at, Date).asc())
        lab_map = {row[0].isoformat(): int(row[1]) for row in (await db.execute(lab_q)).all() if row[0]}

        sec_q = (
            select(cast(SectionProgress.created_at, Date), func.count(SectionProgress.id))
            .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        )
        if s_dt:
            sec_q = sec_q.where(SectionProgress.created_at >= s_dt)
        if e_dt:
            sec_q = sec_q.where(SectionProgress.created_at <= e_dt)
        sec_q = sec_q.group_by(cast(SectionProgress.created_at, Date)).order_by(cast(SectionProgress.created_at, Date).asc())
        sec_map = {row[0].isoformat(): int(row[1]) for row in (await db.execute(sec_q)).all() if row[0]}

        xp_lab_q = (
            select(cast(LabProgress.created_at, Date), func.coalesce(func.sum(LabProgress.xp_awarded), 0))
            .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        )
        if s_dt:
            xp_lab_q = xp_lab_q.where(LabProgress.created_at >= s_dt)
        if e_dt:
            xp_lab_q = xp_lab_q.where(LabProgress.created_at <= e_dt)
        xp_lab_rows = (await db.execute(xp_lab_q.group_by(cast(LabProgress.created_at, Date)))).all()

        xp_sec_q = (
            select(cast(SectionProgress.created_at, Date), func.coalesce(func.sum(SectionProgress.xp_awarded), 0))
            .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        )
        if s_dt:
            xp_sec_q = xp_sec_q.where(SectionProgress.created_at >= s_dt)
        if e_dt:
            xp_sec_q = xp_sec_q.where(SectionProgress.created_at <= e_dt)
        xp_sec_rows = (await db.execute(xp_sec_q.group_by(cast(SectionProgress.created_at, Date)))).all()

        xp_map: dict[str, int] = {}
        for row in xp_lab_rows + xp_sec_rows:
            if row[0]:
                k = row[0].isoformat()
                xp_map[k] = xp_map.get(k, 0) + int(row[1])

        mem_q = (
            select(cast(OrganizationMembership.joined_at, Date), func.count(OrganizationMembership.id))
            .where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status != "removed",
            )
        )
        if s_dt:
            mem_q = mem_q.where(OrganizationMembership.joined_at >= s_dt)
        if e_dt:
            mem_q = mem_q.where(OrganizationMembership.joined_at <= e_dt)
        mem_q = mem_q.group_by(cast(OrganizationMembership.joined_at, Date)).order_by(cast(OrganizationMembership.joined_at, Date).asc())
        mem_map = {row[0].isoformat(): int(row[1]) for row in (await db.execute(mem_q)).all() if row[0]}

        lrn_q = (
            select(cast(OrganizationMembership.joined_at, Date), func.count(func.distinct(OrganizationMembership.id)))
            .join(Role, Role.id == OrganizationMembership.role_id)
            .where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status != "removed",
                Role.slug == "learner",
            )
        )
        if s_dt:
            lrn_q = lrn_q.where(OrganizationMembership.joined_at >= s_dt)
        if e_dt:
            lrn_q = lrn_q.where(OrganizationMembership.joined_at <= e_dt)
        lrn_q = lrn_q.group_by(cast(OrganizationMembership.joined_at, Date)).order_by(cast(OrganizationMembership.joined_at, Date).asc())
        lrn_map = {row[0].isoformat(): int(row[1]) for row in (await db.execute(lrn_q)).all() if row[0]}

        act_lab_q = (
            select(cast(LabProgress.created_at, Date).label("d"), LabProgress.organization_membership_id.label("mid"))
            .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        )
        act_sec_q = (
            select(cast(SectionProgress.created_at, Date).label("d"), SectionProgress.organization_membership_id.label("mid"))
            .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
            .where(OrganizationMembership.organization_id == org.id)
        )
        if s_dt:
            act_lab_q = act_lab_q.where(LabProgress.created_at >= s_dt)
            act_sec_q = act_sec_q.where(SectionProgress.created_at >= s_dt)
        if e_dt:
            act_lab_q = act_lab_q.where(LabProgress.created_at <= e_dt)
            act_sec_q = act_sec_q.where(SectionProgress.created_at <= e_dt)
        act_union = act_lab_q.union(act_sec_q).subquery()
        act_rows = (
            await db.execute(
                select(act_union.c.d, func.count(func.distinct(act_union.c.mid))).group_by(act_union.c.d)
            )
        ).all()
        act_map = {row[0].isoformat(): int(row[1]) for row in act_rows if row[0]}

        return AnalyticsTrendsResponse(
            period=period,
            start_date=s_dt.isoformat() if s_dt else None,
            end_date=e_dt.isoformat() if e_dt else None,
            lab_completions=fill_date_series(lab_map, s_dt, e_dt),
            section_completions=fill_date_series(sec_map, s_dt, e_dt),
            xp_earned=fill_xp_series(xp_map, s_dt, e_dt),
            new_members=fill_date_series(mem_map, s_dt, e_dt),
            new_learners=fill_date_series(lrn_map, s_dt, e_dt),
            active_learners=fill_date_series(act_map, s_dt, e_dt),
        )

    @staticmethod
    async def get_organization_cohorts(db: AsyncSession, org: Organization) -> list[CohortAnalyticsItem]:
        cohorts = (
            await db.execute(
                select(Cohort).where(Cohort.organization_id == org.id).order_by(Cohort.created_at.desc())
            )
        ).scalars().all()

        results: list[CohortAnalyticsItem] = []
        for c in cohorts:
            mem_ids = list(
                (
                    await db.execute(
                        select(CohortMembership.organization_membership_id).where(
                            CohortMembership.cohort_id == c.id,
                            CohortMembership.removed_at.is_(None),
                        )
                    )
                ).scalars().all()
            )
            member_count = len(mem_ids)

            if member_count == 0:
                results.append(
                    CohortAnalyticsItem(
                        cohort_id=c.id, name=c.name, status=c.status,
                        starts_at=c.starts_at, ends_at=c.ends_at,
                        member_count=0, learners_started=0, completed_labs=0,
                        completed_sections=0, total_verified_xp=0, total_unverified_xp=0,
                    )
                )
                continue

            lab_count = await db.scalar(
                select(func.count(LabProgress.id)).where(LabProgress.organization_membership_id.in_(mem_ids))
            ) or 0
            sec_count = await db.scalar(
                select(func.count(SectionProgress.id)).where(SectionProgress.organization_membership_id.in_(mem_ids))
            ) or 0
            started_count = await db.scalar(
                select(func.count(func.distinct(LabProgress.organization_membership_id))).where(
                    LabProgress.organization_membership_id.in_(mem_ids)
                )
            ) or 0

            xp_row = (
                await db.execute(
                    select(
                        func.coalesce(func.sum(OrganizationMembership.total_xp), 0),
                        func.coalesce(func.sum(OrganizationMembership.unverified_xp), 0),
                    ).where(OrganizationMembership.id.in_(mem_ids))
                )
            ).first()
            ver_xp = int(xp_row[0]) if xp_row else 0
            unver_xp = int(xp_row[1]) if xp_row else 0

            results.append(
                CohortAnalyticsItem(
                    cohort_id=c.id, name=c.name, status=c.status,
                    starts_at=c.starts_at, ends_at=c.ends_at,
                    member_count=member_count, learners_started=started_count,
                    completed_labs=lab_count, completed_sections=sec_count,
                    total_verified_xp=ver_xp, total_unverified_xp=unver_xp,
                )
            )

        return results

    @staticmethod
    async def get_cohort_detail(db: AsyncSession, org: Organization, cohort_id: int) -> CohortDetailAnalyticsResponse:
        cohort = (
            await db.execute(select(Cohort).where(Cohort.id == cohort_id, Cohort.organization_id == org.id))
        ).scalar_one_or_none()
        if not cohort:
            raise ValueError(f"Cohort with id {cohort_id} not found in this organization")

        cm_stmt = (
            select(CohortMembership, OrganizationMembership, User)
            .join(OrganizationMembership, OrganizationMembership.id == CohortMembership.organization_membership_id)
            .join(User, User.id == OrganizationMembership.user_id)
            .where(CohortMembership.cohort_id == cohort.id, CohortMembership.removed_at.is_(None))
            .order_by(User.username.asc())
        )
        cm_rows = (await db.execute(cm_stmt)).all()

        learners: list[CohortLearnerProgressItem] = []
        mem_ids = []
        for cm, mem, user in cm_rows:
            mem_ids.append(mem.id)
            lab_cnt = await db.scalar(
                select(func.count(LabProgress.id)).where(LabProgress.organization_membership_id == mem.id)
            ) or 0
            sec_cnt = await db.scalar(
                select(func.count(SectionProgress.id)).where(SectionProgress.organization_membership_id == mem.id)
            ) or 0
            last_lab = await db.scalar(
                select(func.max(LabProgress.created_at)).where(LabProgress.organization_membership_id == mem.id)
            )
            last_sec = await db.scalar(
                select(func.max(SectionProgress.created_at)).where(SectionProgress.organization_membership_id == mem.id)
            )
            latest_active = max(filter(None, [last_lab, last_sec]), default=None)

            learners.append(
                CohortLearnerProgressItem(
                    user_id=user.id, username=user.username, email=user.email,
                    joined_at=cm.joined_at, completed_labs=lab_cnt, completed_sections=sec_cnt,
                    verified_xp=mem.total_xp, unverified_xp=mem.unverified_xp, last_active_at=latest_active,
                )
            )

        activity_trends: list[ActivityTrendPoint] = []
        if mem_ids:
            trend_q = (
                select(cast(LabProgress.created_at, Date), func.count(LabProgress.id))
                .where(LabProgress.organization_membership_id.in_(mem_ids))
                .group_by(cast(LabProgress.created_at, Date))
                .order_by(cast(LabProgress.created_at, Date).asc())
            )
            trend_rows = (await db.execute(trend_q)).all()
            activity_trends = [ActivityTrendPoint(date=r[0].isoformat(), count=int(r[1])) for r in trend_rows if r[0]]

        cohort_item = CohortAnalyticsItem(
            cohort_id=cohort.id, name=cohort.name, status=cohort.status,
            starts_at=cohort.starts_at, ends_at=cohort.ends_at,
            member_count=len(learners),
            learners_started=sum(1 for l in learners if l.completed_labs > 0),
            completed_labs=sum(l.completed_labs for l in learners),
            completed_sections=sum(l.completed_sections for l in learners),
            total_verified_xp=sum(l.verified_xp for l in learners),
            total_unverified_xp=sum(l.unverified_xp for l in learners),
        )

        return CohortDetailAnalyticsResponse(cohort=cohort_item, learners=learners, activity_trends=activity_trends)

    @staticmethod
    async def get_organization_paths(db: AsyncSession, org: Organization) -> list[PathAnalyticsItem]:
        paths = (
            await db.execute(
                select(LearningPath).where(LearningPath.organization_id == org.id).order_by(LearningPath.created_at.desc())
            )
        ).scalars().all()

        total_org_members = await db.scalar(
            select(func.count(OrganizationMembership.id)).where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status == "active",
            )
        ) or 0

        sections_rows = (await db.execute(select(Section.id, Section.labs))).all()
        sec_labs_map: dict[str, list[str]] = {r[0]: (r[1] or []) for r in sections_rows}
        modules_rows = (await db.execute(select(Module.id, Module.sections))).all()
        mod_sections_map: dict[str, list[str]] = {r[0]: (r[1] or []) for r in modules_rows}

        results: list[PathAnalyticsItem] = []
        for p in paths:
            mod_ids = p.modules or []
            path_lab_ids: set[str] = {
                l_id
                for m_id in mod_ids
                for s_id in mod_sections_map.get(m_id, [])
                for l_id in sec_labs_map.get(s_id, [])
            }

            if p.visibility in ["public", "organization"]:
                learners_with_access = total_org_members
            else:
                cohorts_with_path = (
                    await db.execute(
                        select(Cohort.id).where(
                            Cohort.organization_id == org.id,
                            Cohort.learning_paths.contains([p.id]),
                        )
                    )
                ).scalars().all()
                if cohorts_with_path:
                    learners_with_access = await db.scalar(
                        select(func.count(func.distinct(CohortMembership.organization_membership_id))).where(
                            CohortMembership.cohort_id.in_(cohorts_with_path),
                            CohortMembership.removed_at.is_(None),
                        )
                    ) or 0
                else:
                    learners_with_access = 0

            if path_lab_ids:
                lab_list = list(path_lab_ids)
                learners_with_prog = await db.scalar(
                    select(func.count(func.distinct(LabProgress.organization_membership_id)))
                    .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                    .where(OrganizationMembership.organization_id == org.id, LabProgress.lab_id.in_(lab_list))
                ) or 0
                completed_labs_count = await db.scalar(
                    select(func.count(LabProgress.id))
                    .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                    .where(OrganizationMembership.organization_id == org.id, LabProgress.lab_id.in_(lab_list))
                ) or 0
            else:
                learners_with_prog = 0
                completed_labs_count = 0

            results.append(
                PathAnalyticsItem(
                    path_id=p.id, name=p.name, slug=p.slug,
                    visibility=p.visibility, status=p.status,
                    module_count=len(mod_ids), module_ids=mod_ids,
                    learners_with_access=learners_with_access,
                    learners_with_progress=learners_with_prog,
                    completed_labs=completed_labs_count,
                )
            )

        return results

    @classmethod
    async def get_path_detail(cls, db: AsyncSession, org: Organization, path_id: int) -> PathDetailAnalyticsResponse:
        paths = await cls.get_organization_paths(db, org)
        matched_item = next((p for p in paths if p.path_id == path_id), None)
        if not matched_item:
            raise ValueError(f"Learning path with id {path_id} not found in this organization")

        path_mod_ids = matched_item.module_ids
        modules = (
            await db.execute(select(Module).where(Module.id.in_(path_mod_ids)))
        ).scalars().all() if path_mod_ids else []

        sections_rows = (await db.execute(select(Section.id, Section.labs))).all()
        sec_labs_map: dict[str, list[str]] = {r[0]: (r[1] or []) for r in sections_rows}

        module_details: list[PathModuleDetailItem] = []
        for m in modules:
            sec_ids = m.sections or []
            all_labs = [lid for sid in sec_ids for lid in sec_labs_map.get(sid, [])]
            if all_labs:
                comp_labs = await db.scalar(
                    select(func.count(LabProgress.id))
                    .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                    .where(OrganizationMembership.organization_id == org.id, LabProgress.lab_id.in_(all_labs))
                ) or 0
            else:
                comp_labs = 0

            module_details.append(
                PathModuleDetailItem(
                    module_id=m.id, title=m.title, status=m.status,
                    total_labs=len(all_labs), total_sections=len(sec_ids), completed_labs=comp_labs,
                )
            )

        return PathDetailAnalyticsResponse(path=matched_item, modules=module_details)

    @staticmethod
    async def get_content_analytics(db: AsyncSession, org: Organization) -> ContentAnalyticsResponse:
        modules = (
            await db.execute(
                select(Module).where(or_(Module.status.in_(VERIFIED_MODULE_STATUSES), Module.owner_organization_id == org.id))
            )
        ).scalars().all()
        sections = (
            await db.execute(
                select(Section).where(or_(Section.owner_organization_id == org.id, Section.owner_organization_id == 1))
            )
        ).scalars().all()
        labs = (
            await db.execute(
                select(Lab).where(or_(Lab.owner_organization_id == org.id, Lab.owner_organization_id == 1))
            )
        ).scalars().all()

        sec_dict = {s.id: s for s in sections}
        lab_dict = {l.id: l for l in labs}

        lab_comp_rows = (
            await db.execute(
                select(
                    LabProgress.lab_id,
                    func.count(LabProgress.id).label("total_comp"),
                    func.count(func.distinct(LabProgress.organization_membership_id)).label("distinct_learners"),
                )
                .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                .where(OrganizationMembership.organization_id == org.id)
                .group_by(LabProgress.lab_id)
            )
        ).all()
        lab_stats: dict[str, tuple[int, int]] = {r[0]: (int(r[1]), int(r[2])) for r in lab_comp_rows}

        sec_comp_rows = (
            await db.execute(
                select(
                    SectionProgress.section_id,
                    func.count(SectionProgress.id).label("total_comp"),
                    func.count(func.distinct(SectionProgress.organization_membership_id)).label("distinct_learners"),
                )
                .join(OrganizationMembership, OrganizationMembership.id == SectionProgress.organization_membership_id)
                .where(OrganizationMembership.organization_id == org.id)
                .group_by(SectionProgress.section_id)
            )
        ).all()
        sec_stats: dict[str, tuple[int, int]] = {r[0]: (int(r[1]), int(r[2])) for r in sec_comp_rows}

        lab_metrics = [
            ContentItemMetric(
                id=lab_id,
                title=lab_dict[lab_id].title if lab_id in lab_dict else lab_id,
                status="verified" if (lab_id in lab_dict and lab_dict[lab_id].owner_organization_id == 1) else "custom",
                owner_organization_id=lab_dict[lab_id].owner_organization_id if lab_id in lab_dict else None,
                is_tld_owned=(lab_dict[lab_id].owner_organization_id == 1 if lab_id in lab_dict else False),
                completions_count=comp_cnt,
                distinct_learners_count=lrn_cnt,
            )
            for lab_id, (comp_cnt, lrn_cnt) in lab_stats.items()
        ]
        lab_metrics.sort(key=lambda x: x.completions_count, reverse=True)

        sec_metrics = [
            ContentItemMetric(
                id=sec_id,
                title=sec_dict[sec_id].title if sec_id in sec_dict else sec_id,
                status="verified" if (sec_id in sec_dict and sec_dict[sec_id].owner_organization_id == 1) else "custom",
                owner_organization_id=sec_dict[sec_id].owner_organization_id if sec_id in sec_dict else None,
                is_tld_owned=(sec_dict[sec_id].owner_organization_id == 1 if sec_id in sec_dict else False),
                completions_count=comp_cnt,
                distinct_learners_count=lrn_cnt,
            )
            for sec_id, (comp_cnt, lrn_cnt) in sec_stats.items()
        ]
        sec_metrics.sort(key=lambda x: x.completions_count, reverse=True)

        module_metrics: list[ContentItemMetric] = []
        verified_mod_count = 0
        unverified_mod_count = 0
        tld_mod_count = 0
        org_mod_count = 0
        verified_lab_comps = 0
        unverified_lab_comps = 0

        topic_agg: dict[str, dict[str, Any]] = {}
        diff_agg: dict[str, dict[str, Any]] = {}

        # Preload member -> completed lab_ids once to compute module completion rates & topic/difficulty distinct learners
        org_member_labs_rows = (
            await db.execute(
                select(LabProgress.organization_membership_id, LabProgress.lab_id)
                .join(OrganizationMembership, OrganizationMembership.id == LabProgress.organization_membership_id)
                .where(OrganizationMembership.organization_id == org.id)
            )
        ).all()
        lab_to_members: dict[str, set[int]] = {}
        member_to_labs: dict[int, set[str]] = {}
        for mid, lid in org_member_labs_rows:
            lab_to_members.setdefault(lid, set()).add(mid)
            member_to_labs.setdefault(mid, set()).add(lid)

        for m in modules:
            is_verified = is_module_verified(m.status)
            is_tld = m.owner_organization_id == 1 or m.owner_organization_id is None
            if is_verified:
                verified_mod_count += 1
            else:
                unverified_mod_count += 1
            if is_tld:
                tld_mod_count += 1
            else:
                org_mod_count += 1

            mod_labs = [lid for sid in (m.sections or []) if sid in sec_dict and sec_dict[sid].labs for lid in sec_dict[sid].labs]
            tot_comp = 0
            mod_members: set[int] = set()
            for lid in mod_labs:
                c_cnt, _ = lab_stats.get(lid, (0, 0))
                tot_comp += c_cnt
                mod_members.update(lab_to_members.get(lid, set()))
                if is_verified:
                    verified_lab_comps += c_cnt
                else:
                    unverified_lab_comps += c_cnt

            distinct_cnt = len(mod_members)
            mod_lab_set = set(mod_labs)
            completed_all_count = (
                sum(1 for mid in mod_members if mod_lab_set.issubset(member_to_labs.get(mid, set())))
                if mod_lab_set
                else 0
            )
            completion_rate_pct = round((completed_all_count / distinct_cnt) * 100.0, 1) if distinct_cnt > 0 else 0.0

            t_key = (m.topic or "general").strip().lower()
            t_entry = topic_agg.setdefault(t_key, {"modules": 0, "completions": 0, "members": set()})
            t_entry["modules"] += 1
            t_entry["completions"] += tot_comp
            t_entry["members"].update(mod_members)

            d_key = (m.difficulty or "unspecified").strip().lower()
            d_entry = diff_agg.setdefault(d_key, {"modules": 0, "completions": 0, "members": set()})
            d_entry["modules"] += 1
            d_entry["completions"] += tot_comp
            d_entry["members"].update(mod_members)

            module_metrics.append(
                ContentItemMetric(
                    id=m.id,
                    title=m.title,
                    status=m.status,
                    owner_organization_id=m.owner_organization_id,
                    is_tld_owned=is_tld,
                    completions_count=tot_comp,
                    distinct_learners_count=distinct_cnt,
                    total_labs=len(mod_labs),
                    completion_rate_pct=completion_rate_pct,
                )
            )

        module_metrics.sort(key=lambda x: x.completions_count, reverse=True)
        least_completed_modules = sorted(module_metrics, key=lambda x: x.completions_count)[:10]

        by_topic = sorted(
            [
                TopicMetric(
                    topic=k,
                    modules_count=v["modules"],
                    completions_count=v["completions"],
                    distinct_learners_count=len(v["members"]),
                )
                for k, v in topic_agg.items()
            ],
            key=lambda x: x.completions_count,
            reverse=True,
        )
        by_difficulty = sorted(
            [
                DifficultyMetric(
                    difficulty=k,
                    modules_count=v["modules"],
                    completions_count=v["completions"],
                    distinct_learners_count=len(v["members"]),
                )
                for k, v in diff_agg.items()
            ],
            key=lambda x: x.completions_count,
            reverse=True,
        )

        return ContentAnalyticsResponse(
            most_completed_modules=module_metrics[:10],
            most_completed_sections=sec_metrics[:10],
            most_completed_labs=lab_metrics[:10],
            least_completed_modules=least_completed_modules,
            verified_modules_count=verified_mod_count,
            unverified_modules_count=unverified_mod_count,
            verified_lab_completions=verified_lab_comps,
            unverified_lab_completions=unverified_lab_comps,
            tld_owned_modules_count=tld_mod_count,
            org_owned_modules_count=org_mod_count,
            by_topic=by_topic,
            by_difficulty=by_difficulty,
        )

    @staticmethod
    async def get_xp_analytics(db: AsyncSession, org: Organization) -> XpAnalyticsResponse:
        mems = (
            await db.execute(
                select(OrganizationMembership.total_xp, OrganizationMembership.unverified_xp).where(
                    OrganizationMembership.organization_id == org.id,
                    OrganizationMembership.status == "active",
                )
            )
        ).all()

        xp_list = [int(m[0]) for m in mems]
        unver_list = [int(m[1]) for m in mems]

        distribution = [
            XpRangeDistribution(range_label="0 XP", learner_count=sum(1 for x in xp_list if x == 0)),
            XpRangeDistribution(range_label="1 - 100 XP", learner_count=sum(1 for x in xp_list if 1 <= x <= 100)),
            XpRangeDistribution(range_label="101 - 500 XP", learner_count=sum(1 for x in xp_list if 101 <= x <= 500)),
            XpRangeDistribution(range_label="501 - 1000 XP", learner_count=sum(1 for x in xp_list if 501 <= x <= 1000)),
            XpRangeDistribution(range_label="1001+ XP", learner_count=sum(1 for x in xp_list if x > 1000)),
        ]

        cohorts = (await db.execute(select(Cohort).where(Cohort.organization_id == org.id))).scalars().all()
        cohort_xp_summaries: list[CohortXpSummary] = []
        for c in cohorts:
            mem_ids = (
                await db.execute(
                    select(CohortMembership.organization_membership_id).where(
                        CohortMembership.cohort_id == c.id,
                        CohortMembership.removed_at.is_(None),
                    )
                )
            ).scalars().all()
            if mem_ids:
                row = (
                    await db.execute(
                        select(
                            func.coalesce(func.sum(OrganizationMembership.total_xp), 0),
                            func.coalesce(func.sum(OrganizationMembership.unverified_xp), 0),
                        ).where(OrganizationMembership.id.in_(mem_ids))
                    )
                ).first()
                c_ver = int(row[0]) if row else 0
                c_unver = int(row[1]) if row else 0
            else:
                c_ver, c_unver = 0, 0

            cohort_xp_summaries.append(
                CohortXpSummary(cohort_id=c.id, cohort_name=c.name, verified_xp=c_ver, unverified_xp=c_unver)
            )

        return XpAnalyticsResponse(
            total_verified_xp=sum(xp_list),
            total_unverified_xp=sum(unver_list),
            average_xp=round(float(statistics.mean(xp_list)), 2) if xp_list else 0.0,
            median_xp=round(float(statistics.median(xp_list)), 2) if xp_list else 0.0,
            max_xp=max(xp_list) if xp_list else 0,
            min_xp=min(xp_list) if xp_list else 0,
            distribution=distribution,
            cohort_xp=cohort_xp_summaries,
        )

    @staticmethod
    async def get_learners_analytics(
        db: AsyncSession,
        org: Organization,
        cohort_id: int | None = None,
        search: str | None = None,
    ) -> list[LearnerAnalyticsItem]:
        stmt = (
            select(OrganizationMembership, User)
            .join(User, User.id == OrganizationMembership.user_id)
            .where(
                OrganizationMembership.organization_id == org.id,
                OrganizationMembership.status == "active",
            )
        )
        if search:
            s_term = f"%{search.strip().lower()}%"
            stmt = stmt.where(or_(func.lower(User.username).like(s_term), func.lower(User.email).like(s_term)))
        if cohort_id:
            stmt = stmt.join(
                CohortMembership,
                and_(
                    CohortMembership.organization_membership_id == OrganizationMembership.id,
                    CohortMembership.cohort_id == cohort_id,
                    CohortMembership.removed_at.is_(None),
                ),
            )

        stmt = stmt.order_by(OrganizationMembership.total_xp.desc(), OrganizationMembership.joined_at.asc())
        rows = (await db.execute(stmt)).all()

        results: list[LearnerAnalyticsItem] = []
        for mem, user in rows:
            role_slug = await db.scalar(select(Role.slug).where(Role.id == mem.role_id))
            lab_cnt = await db.scalar(
                select(func.count(LabProgress.id)).where(LabProgress.organization_membership_id == mem.id)
            ) or 0
            sec_cnt = await db.scalar(
                select(func.count(SectionProgress.id)).where(SectionProgress.organization_membership_id == mem.id)
            ) or 0
            last_lab = await db.scalar(
                select(func.max(LabProgress.created_at)).where(LabProgress.organization_membership_id == mem.id)
            )
            last_sec = await db.scalar(
                select(func.max(SectionProgress.created_at)).where(SectionProgress.organization_membership_id == mem.id)
            )
            latest_active = max(filter(None, [last_lab, last_sec]), default=None)
            c_names = (
                await db.execute(
                    select(Cohort.name)
                    .join(CohortMembership, CohortMembership.cohort_id == Cohort.id)
                    .where(
                        CohortMembership.organization_membership_id == mem.id,
                        CohortMembership.removed_at.is_(None),
                    )
                )
            ).scalars().all()

            results.append(
                LearnerAnalyticsItem(
                    user_id=user.id, username=user.username, email=user.email,
                    membership_id=mem.id, role=role_slug or "learner", joined_at=mem.joined_at,
                    total_xp=mem.total_xp + mem.unverified_xp, verified_xp=mem.total_xp,
                    unverified_xp=mem.unverified_xp, completed_labs_count=lab_cnt,
                    completed_sections_count=sec_cnt, last_active_at=latest_active, cohorts=list(c_names),
                )
            )

        return results

    @staticmethod
    async def get_learner_detail(
        db: AsyncSession,
        org: Organization,
        user_id: int,
    ) -> LearnerDetailAnalyticsResponse:
        mem_row = (
            await db.execute(
                select(OrganizationMembership, User)
                .join(User, User.id == OrganizationMembership.user_id)
                .where(
                    OrganizationMembership.organization_id == org.id,
                    OrganizationMembership.user_id == user_id,
                    OrganizationMembership.status == "active",
                )
            )
        ).first()
        if not mem_row:
            raise ValueError(f"User {user_id} does not have an active membership in this organization")

        mem, user = mem_row
        role_slug = await db.scalar(select(Role.slug).where(Role.id == mem.role_id))
        c_names = (
            await db.execute(
                select(Cohort.name)
                .join(CohortMembership, CohortMembership.cohort_id == Cohort.id)
                .where(
                    CohortMembership.organization_membership_id == mem.id,
                    CohortMembership.removed_at.is_(None),
                )
            )
        ).scalars().all()

        modules = (await db.execute(select(Module))).scalars().all()
        sections = (await db.execute(select(Section))).scalars().all()
        labs = (await db.execute(select(Lab))).scalars().all()

        lab_dict = {l.id: l for l in labs}
        sec_dict = {s.id: s for s in sections}
        mod_dict = {m.id: m for m in modules}

        lab_to_section = {lid: s.id for s in sections for lid in (s.labs or [])}
        section_to_module = {sid: m.id for m in modules for sid in (m.sections or [])}

        lab_progs = (
            await db.execute(
                select(LabProgress).where(LabProgress.organization_membership_id == mem.id).order_by(LabProgress.created_at.desc())
            )
        ).scalars().all()

        completed_labs: list[LearnerCompletedLabItem] = []
        for lp in lab_progs:
            l_obj = lab_dict.get(lp.lab_id)
            sec_id = lab_to_section.get(lp.lab_id)
            mod_id = section_to_module.get(sec_id) if sec_id else None
            m_obj = mod_dict.get(mod_id) if mod_id else None
            completed_labs.append(
                LearnerCompletedLabItem(
                    lab_id=lp.lab_id,
                    title=l_obj.title if l_obj else lp.lab_id,
                    module_id=mod_id,
                    module_title=m_obj.title if m_obj else None,
                    xp_awarded=lp.xp_awarded,
                    completed_at=lp.created_at,
                )
            )

        sec_progs = (
            await db.execute(
                select(SectionProgress).where(SectionProgress.organization_membership_id == mem.id).order_by(SectionProgress.created_at.desc())
            )
        ).scalars().all()

        completed_sections = [
            LearnerCompletedSectionItem(
                section_id=sp.section_id,
                title=sec_dict[sp.section_id].title if sp.section_id in sec_dict else sp.section_id,
                module_id=section_to_module.get(sp.section_id),
                xp_awarded=sp.xp_awarded,
                completed_at=sp.created_at,
            )
            for sp in sec_progs
        ]

        completed_lab_ids = {lp.lab_id for lp in lab_progs}
        completed_sec_ids = {sp.section_id for sp in sec_progs}

        module_progress: list[LearnerModuleProgressItem] = []
        for m in modules:
            sec_ids = m.sections or []
            all_mod_labs = [lid for sid in sec_ids if sid in sec_dict and sec_dict[sid].labs for lid in sec_dict[sid].labs]
            done_labs = sum(1 for lid in all_mod_labs if lid in completed_lab_ids)
            done_secs = sum(1 for sid in sec_ids if sid in completed_sec_ids)
            if done_labs > 0 or done_secs > 0:
                tot_items = len(all_mod_labs) + len(sec_ids)
                done_items = done_labs + done_secs
                pct = round((done_items / tot_items * 100), 1) if tot_items > 0 else 0.0
                module_progress.append(
                    LearnerModuleProgressItem(
                        module_id=m.id, title=m.title, status=m.status,
                        completed_labs=done_labs, total_labs=len(all_mod_labs),
                        completed_sections=done_secs, total_sections=len(sec_ids),
                        percent_complete=pct,
                    )
                )

        module_progress.sort(key=lambda x: x.percent_complete, reverse=True)
        latest_active = max(
            filter(
                None,
                [
                    completed_labs[0].completed_at if completed_labs else None,
                    completed_sections[0].completed_at if completed_sections else None,
                ],
            ),
            default=None,
        )

        learner_item = LearnerAnalyticsItem(
            user_id=user.id, username=user.username, email=user.email,
            membership_id=mem.id, role=role_slug or "learner", joined_at=mem.joined_at,
            total_xp=mem.total_xp + mem.unverified_xp, verified_xp=mem.total_xp,
            unverified_xp=mem.unverified_xp, completed_labs_count=len(completed_labs),
            completed_sections_count=len(completed_sections), last_active_at=latest_active,
            cohorts=list(c_names),
        )

        return LearnerDetailAnalyticsResponse(
            learner=learner_item,
            completed_labs=completed_labs,
            completed_sections=completed_sections,
            module_progress=module_progress,
        )

