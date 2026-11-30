# web/backend/app/schemas/user.py

from pydantic import BaseModel, EmailStr


class ProfileUpdateRequest(BaseModel):
    username: str | None = None
    email: EmailStr | None = None


class PasswordUpdateRequest(BaseModel):
    old_password: str
    new_password: str


class MeResponse(BaseModel):
    id: int
    username: str
    email: str
    xp: int
    unverified_xp: int = 0
    is_maintainer: bool = False
    is_admin: bool = False
    can_manage_workspaces: bool = False
    platform_permissions: list[str] = []
    completed_labs: list[str]       # lab IDs (from lab_progress)
    completed_sections: list[str]   # section IDs (from section_progress — reading/questions)

