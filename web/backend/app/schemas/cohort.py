# web/backend/app/schemas/cohort.py

from datetime import datetime
from pydantic import BaseModel


class CohortMemberResponse(BaseModel):
    membership_id: int
    cohort_membership_id: int
    user_id: int
    username: str
    email: str
    total_xp: int = 0
    joined_at: datetime


class CohortCreateRequest(BaseModel):
    name: str
    description: str | None = None
    status: str = "active"
    learning_paths: list[int] = []
    starts_at: datetime
    ends_at: datetime


class CohortUpdateRequest(BaseModel):
    name: str | None = None
    description: str | None = None
    status: str | None = None
    learning_paths: list[int] | None = None
    starts_at: datetime | None = None
    ends_at: datetime | None = None


class CohortMemberAddRequest(BaseModel):
    user_id: int


class CohortResponse(BaseModel):
    id: int
    organization_id: int
    name: str
    description: str | None = None
    status: str
    learning_paths: list[int] = []
    starts_at: datetime
    ends_at: datetime
    created_at: datetime
    enrollment_status: str | None = None  # "enrolled" | "pending" | "rejected" | "none"


class CohortEnrollmentRequestResponse(BaseModel):
    id: int
    cohort_id: int
    cohort_name: str | None = None
    organization_membership_id: int
    user_id: int
    username: str
    email: str
    status: str
    reviewed_by: int | None = None
    reviewed_at: datetime | None = None
    created_at: datetime


class LearningPathCreateRequest(BaseModel):
    name: str
    slug: str
    description: str | None = None
    visibility: str | None = None  # 'public' or 'private', falls back to Module E setting
    status: str = "active"
    modules: list[str] = []


class LearningPathUpdateRequest(BaseModel):
    name: str | None = None
    description: str | None = None
    visibility: str | None = None  # 'public' or 'private'
    status: str | None = None
    modules: list[str] | None = None


class LearningPathResponse(BaseModel):
    id: int
    organization_id: int
    name: str
    slug: str
    description: str | None = None
    visibility: str
    status: str
    modules: list[str] = []
    module_count: int = 0
    created_at: datetime

