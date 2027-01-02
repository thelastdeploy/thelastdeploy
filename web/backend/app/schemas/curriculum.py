# web/backend/app/schemas/curriculum.py

from datetime import datetime
from pydantic import BaseModel


class LabSchema(BaseModel):
    id: str
    title: str
    order: int = 0
    xp: int
    estimated_minutes: int | None = None
    environment_profile: str = "tld-ubuntu"
    seed_commands: str | None = None
    completed: bool = False
    xp_awarded: int = 0
    version: int = 1

    class Config:
        from_attributes = True


class LabDetail(BaseModel):
    """Response for GET /labs/:id — includes location metadata for agent sync."""
    id: str
    module_id: str = ""
    section_id: str = ""
    data: LabSchema


class SectionSchema(BaseModel):
    id: str
    title: str
    order: int = 0
    xp: int = 10                    # reading XP from section.yaml
    content: str | None = None
    labs: list[LabSchema] = []
    section_completed: bool = False  # reading scroll / future: questions
    version: int = 1

    class Config:
        from_attributes = True


class AuthorInfo(BaseModel):
    name: str
    is_official: bool


class ModuleListItem(BaseModel):
    id: str
    title: str
    description: str | None
    topic: str | None
    difficulty: str | None
    estimated_minutes: int | None
    total_xp: int = 0
    total_sections: int = 0
    completed_sections: int = 0
    version: int = 1
    author: AuthorInfo
    status: str = "verified"
    is_official_verified: bool = False
    is_active: bool = True


class ModuleListResponse(BaseModel):
    modules: list[ModuleListItem]
    total: int


class ModuleDetail(BaseModel):
    id: str
    title: str
    description: str | None
    topic: str | None
    difficulty: str | None
    estimated_minutes: int | None
    shared_seed: list[str] = []
    total_xp: int
    total_sections: int
    sections: list[SectionSchema]
    version: int = 1
    author: AuthorInfo
    status: str = "verified"
    is_official_verified: bool = False
    is_active: bool = True


class ModuleSummary(BaseModel):
    """Lightweight for GET /modules/:id (tld sync -m)."""
    id: str
    title: str
    description: str | None
    topic: str | None
    difficulty: str | None
    estimated_minutes: int | None
    shared_seed: list[str] = []
    total_xp: int
    total_sections: int
    version: int = 1
    author: AuthorInfo
    status: str = "verified"
    is_official_verified: bool = False
    is_active: bool = True


class ModuleStatusUpdateRequest(BaseModel):
    is_active: bool | None = None
    is_verified: bool | None = None


class VerifyLabXP(BaseModel):
    id: str
    xp: int


class VerifySectionXP(BaseModel):
    id: str
    xp: int
    labs: list[VerifyLabXP] = []


class VerifyModulePayload(BaseModel):
    sections: list[VerifySectionXP] = []


class RejectModulePayload(BaseModel):
    reason: str | None = None


class CompleteSectionResponse(BaseModel):
    xp_awarded: int
    total_xp: int


class ResultRequest(BaseModel):
    lab_id: str
    section_id: str
    passed: bool
    output: str | None = None
    ran_at: datetime | None = None
    signature: str | None = None
    queued_at: datetime | None = None
    validator_hash: str | None = None


class ResultResponse(BaseModel):
    xp_awarded: int


class AdoptModuleRequest(BaseModel):
    tld_module_id: str
    custom_id: str | None = None
    custom_title: str | None = None

