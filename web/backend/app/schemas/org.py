# web/backend/app/schemas/org.py

from datetime import datetime
from pydantic import BaseModel


class OrganizationResponse(BaseModel):
    id: int
    name: str
    slug: str
    type: str
    is_platform: bool
    status: str
    domains: list[str] = []
    roles: list[str] = []
    permissions: list[str] = []
    total_xp: int = 0
    unverified_xp: int = 0
    joined_at: datetime | None = None
    is_member: bool = True


class OrganizationCreateRequest(BaseModel):
    name: str
    slug: str
    type: str = "university"  # 'university', 'company', 'other'
    domains: list[str] = []


class OrganizationMemberResponse(BaseModel):
    membership_id: int
    user_id: int
    username: str
    email: str
    status: str
    roles: list[str] = []
    total_xp: int = 0
    unverified_xp: int = 0
    joined_at: datetime


class MemberRoleUpdateRequest(BaseModel):
    role: str  # 'admin', 'instructor', 'learner'


class AuditLogResponse(BaseModel):
    id: int
    organization_id: int | None = None
    actor_user_id: int | None = None
    actor_username: str | None = None
    action: str
    entity_type: str
    entity_id: str | None = None
    metadata: dict = {}
    created_at: datetime

