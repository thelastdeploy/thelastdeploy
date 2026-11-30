# web/backend/app/schemas/rbac.py

from datetime import datetime
from pydantic import BaseModel, Field


class OrgPermissionItemResponse(BaseModel):
    key: str
    description: str


class OrgRoleResponse(BaseModel):
    id: int
    organization_id: int
    name: str
    slug: str
    description: str | None = None
    permissions: list[str] = []
    member_count: int = 0
    is_caller_role: bool = False
    can_delete: bool = True
    can_remove_roles_manage: bool = True
    created_at: datetime


class OrgRoleCreateRequest(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    slug: str | None = Field(default=None, max_length=100)
    description: str | None = None
    permissions: list[str] = []


class OrgRoleUpdateRequest(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=100)
    description: str | None = None
    permissions: list[str] | None = None


class MemberRoleBatchItem(BaseModel):
    user_id: int
    role: str


class MemberRoleBatchUpdateRequest(BaseModel):
    updates: list[MemberRoleBatchItem]


class MemberBulkRemoveRequest(BaseModel):
    user_ids: list[int]

