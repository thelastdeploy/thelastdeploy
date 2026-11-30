# web/backend/app/schemas/auth.py

from datetime import datetime
from pydantic import BaseModel, EmailStr


class RegisterRequest(BaseModel):
    email: EmailStr
    username: str
    password: str


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    device_key: str


class VerifyEmailRequest(BaseModel):
    token: str


class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ResetPasswordRequest(BaseModel):
    token: str
    password: str


class ResendVerificationRequest(BaseModel):
    email: EmailStr


class MessageResponse(BaseModel):
    detail: str


class SessionResponse(BaseModel):
    id: int
    client_type: str
    user_agent: str | None = None
    ip_address: str | None = None
    created_at: datetime
    expires_at: datetime
    last_used_at: datetime | None = None
    is_current: bool = False


class CLIDeviceCodeResponse(BaseModel):
    device_code: str
    user_code: str
    verification_uri: str
    expires_in: int
    interval: int


class CLIAuthorizeRequest(BaseModel):
    user_code: str
    action: str = "approve"  # "approve" | "deny"


class CLITokenRequest(BaseModel):
    device_code: str


class GitHubLoginRequest(BaseModel):
    code: str


class GoogleLoginRequest(BaseModel):
    code: str
    redirect_uri: str   # Must match what was sent in the authorization URL

