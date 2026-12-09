# web/backend/app/config.py

import os
from pydantic import field_validator
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    DATABASE_URL: str
    SECRET_KEY: str
    ACCESS_TOKEN_EXPIRE_DAYS: int = 7
    ENVIRONMENT: str = "development"
    ENABLE_DOCS: bool | None = None

    # Email Settings
    RESEND_API_KEY: str | None = None
    MAIL_FROM: str = "The Last Deploy <noreply@thelastdeploy.com>"
    SMTP_HOST: str | None = None
    SMTP_PORT: int = 1025
    FRONTEND_URL: str = "http://localhost:3000"

    # GitHub OAuth Settings
    GITHUB_CLIENT_ID: str | None = None
    GITHUB_CLIENT_SECRET: str | None = None

    # Google OAuth Settings
    GOOGLE_CLIENT_ID: str | None = None
    GOOGLE_CLIENT_SECRET: str | None = None

    # GitHub Commit Integration Settings
    GITHUB_TOKEN: str | None = None
    CHALLENGES_REPO: str = "thelastdeploy/thelastdeploy"
    CHALLENGES_BRANCH: str = "main"

    # Analytics Settings
    ANALYTICS_ENABLED: bool = False

    @field_validator("DATABASE_URL", mode="before")
    @classmethod
    def clean_database_url(cls, v: str) -> str:
        if isinstance(v, str):
            v = v.strip()
            if v.startswith("DATABASE_URL="):
                v = v[len("DATABASE_URL="):].strip()
            v = v.strip('"\'').strip()
        return v

    @field_validator("FRONTEND_URL", mode="before")
    @classmethod
    def clean_frontend_url(cls, v: str | None) -> str:
        if isinstance(v, str):
            v = v.strip().strip('"\'').rstrip("/")
        return v or "https://app.thelastdeploy.com"

    class Config:
        env_file = (
            ".env",
            "web/backend/.env",
            os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), ".env"),
        )
        extra = "ignore"

settings = Settings()