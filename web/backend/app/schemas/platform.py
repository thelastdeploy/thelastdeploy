# web/backend/app/schemas/platform.py

from datetime import datetime
from pydantic import BaseModel


class PlatformPermissionItem(BaseModel):
    id: int
    key: str
    description: str


class PlatformUserPermissionSummary(BaseModel):
    id: int
    username: str
    email: str
    permissions: list[str]
    assigned_at: datetime | None = None


class PlatformUserAddRequest(BaseModel):
    identity: str
    permissions: list[str] = []


class PlatformUserPermissionsUpdateRequest(BaseModel):
    permissions: list[str]


class OrgStatusUpdateRequest(BaseModel):
    status: str  # 'active' | 'suspended'
    reason: str | None = None

