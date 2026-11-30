# web/backend/app/schemas/analytics.py

from typing import Any
from pydantic import BaseModel


class AnalyticsTrackRequest(BaseModel):
    event: str
    properties: dict[str, Any] | None = None

