# web/backend/app/schemas/settings.py

from datetime import datetime
from typing import Any
from pydantic import BaseModel


class OrgSettingItemResponse(BaseModel):
    key: str
    value: Any
    category: str
    description: str
    data_type: str
    allowed_values: list[Any] | None = None
    can_edit: bool = True
    required_permission: str | None = None
    updated_at: datetime | None = None


class OrgSettingAdminItemResponse(BaseModel):
    key: str
    is_enabled: bool
    value: Any | None = None
    default: Any
    category: str
    description: str
    data_type: str
    allowed_values: list[Any] | None = None
    updated_at: datetime | None = None


class OrgSettingUpdateRequest(BaseModel):
    value: Any


class OrgSettingEnableRequest(BaseModel):
    initial_value: Any | None = None

