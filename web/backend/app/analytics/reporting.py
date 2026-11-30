# web/backend/app/analytics/reporting.py

from app.analytics.csv_exports import CsvAnalyticsExports
from app.analytics.date_utils import fill_date_series, fill_xp_series, resolve_date_range
from app.analytics.org_reporting import OrgAnalyticsReporting
from app.analytics.platform_reporting import PlatformAnalyticsReporting


class AnalyticsServiceReporting(
    OrgAnalyticsReporting,
    PlatformAnalyticsReporting,
    CsvAnalyticsExports,
):
    """Unified analytics and reporting facade composing org, platform, and CSV modules."""


__all__ = [
    "AnalyticsServiceReporting",
    "fill_date_series",
    "fill_xp_series",
    "resolve_date_range",
]
