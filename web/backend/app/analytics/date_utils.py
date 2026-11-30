# web/backend/app/analytics/date_utils.py

from datetime import datetime, timedelta, timezone
from app.analytics.schemas import ActivityTrendPoint, XpTrendPoint


def resolve_date_range(
    period: str | None,
    start_date: datetime | None,
    end_date: datetime | None,
) -> tuple[datetime | None, datetime | None]:
    """Convert standard period presets or custom dates into UTC datetimes."""
    now = datetime.now(timezone.utc)
    if period == "7d":
        return now - timedelta(days=7), now
    if period == "30d":
        return now - timedelta(days=30), now
    if period == "90d":
        return now - timedelta(days=90), now
    if period == "all":
        return None, None
    if period == "custom" or (start_date or end_date):
        s = start_date.replace(tzinfo=timezone.utc) if start_date and start_date.tzinfo is None else start_date
        e = end_date.replace(tzinfo=timezone.utc) if end_date and end_date.tzinfo is None else end_date
        return s, e
    return now - timedelta(days=30), now


def fill_date_series(
    data_map: dict[str, int],
    start_dt: datetime | None,
    end_dt: datetime | None,
) -> list[ActivityTrendPoint]:
    """Fill gaps in date series with 0 counts between start and end dates."""
    if not start_dt or not end_dt:
        return [ActivityTrendPoint(date=k, count=data_map[k]) for k in sorted(data_map.keys())]

    curr = start_dt.date()
    end_d = end_dt.date()
    points: list[ActivityTrendPoint] = []
    while curr <= end_d:
        k = curr.isoformat()
        points.append(ActivityTrendPoint(date=k, count=data_map.get(k, 0)))
        curr += timedelta(days=1)
    return points


def fill_xp_series(
    data_map: dict[str, int],
    start_dt: datetime | None,
    end_dt: datetime | None,
) -> list[XpTrendPoint]:
    """Fill gaps in XP date series with 0 counts between start and end dates."""
    if not start_dt or not end_dt:
        return [XpTrendPoint(date=k, xp=data_map[k]) for k in sorted(data_map.keys())]

    curr = start_dt.date()
    end_d = end_dt.date()
    points: list[XpTrendPoint] = []
    while curr <= end_d:
        k = curr.isoformat()
        points.append(XpTrendPoint(date=k, xp=data_map.get(k, 0)))
        curr += timedelta(days=1)
    return points

