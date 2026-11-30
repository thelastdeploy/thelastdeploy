# web/backend/app/schemas/builder.py

from datetime import datetime
from pydantic import BaseModel


class BuilderLabInput(BaseModel):
    id: str
    title: str
    order: int
    xp: int = 30
    estimated_minutes: int | None = None
    environment_profile: str = "tld-ubuntu"
    seed_commands: list[str] = []
    validator_script: str | None = None  # None allowed in drafts, verified in publish gate
    cleanup_script: str | None = None
    content_hash: str | None = None
    is_org_owned: bool = True
    original_id: str | None = None


class BuilderSectionInput(BaseModel):
    id: str
    title: str
    order: int
    xp: int = 10
    content: str | None = None          # None allowed in drafts, verified in publish gate
    content_hash: str | None = None
    is_org_owned: bool = True
    original_id: str | None = None
    labs: list[BuilderLabInput] = []


class BuilderModuleInput(BaseModel):
    id: str
    title: str
    description: str | None = None
    topic: str
    difficulty: str
    estimated_minutes: int | None = None
    content_hash: str | None = None
    is_org_owned: bool = True
    original_id: str | None = None
    sections: list[BuilderSectionInput] = []


class LabExportItem(BaseModel):
    id: str
    title: str
    order: int
    estimated_minutes: int | None = None
    environment_profile: str = "tld-ubuntu"
    seed_commands: list[str] = []
    validator_script: str | None = None
    cleanup_script: str | None = None
    raw_lab_yaml: str | None = None
    is_python_validator: bool = False
    content_hash: str | None = None


class SectionExportItem(BaseModel):
    id: str
    title: str
    order: int
    content: str | None = None
    raw_section_yaml: str | None = None
    content_hash: str | None = None
    labs: list[LabExportItem] = []


class ModuleExportResponse(BaseModel):
    id: str
    title: str
    description: str | None = None
    topic: str | None = None
    difficulty: str | None = None
    estimated_minutes: int | None = None
    raw_module_yaml: str | None = None
    content_hash: str | None = None
    owner_organization_id: int
    is_official_verified: bool
    sections: list[SectionExportItem] = []


class BuilderDraftListItem(BaseModel):
    id: str
    title: str
    topic: str | None
    difficulty: str | None
    total_sections: int
    total_xp: int
    status: str                     # 'draft' | 'published' | 'verified'
    is_official_verified: bool = False
    created_at: datetime
    submitted_at: datetime | None


class BuilderModuleDetail(BaseModel):
    id: str
    title: str
    description: str | None
    topic: str | None
    difficulty: str | None
    estimated_minutes: int | None
    status: str
    sections: list[BuilderSectionInput]


class BuilderModuleResponse(BaseModel):
    id: str
    title: str
    status: str = "published"
    is_official_verified: bool = False
    total_sections: int
    total_xp: int
    created_at: datetime

