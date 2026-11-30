# web/backend/app/services/auth/session.py

import secrets
from datetime import datetime, timedelta, timezone
from fastapi import Request
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import create_access_token, hash_token
from app.config import settings
from app.models import User, UserSession


async def create_user_session(
    db: AsyncSession,
    user: User,
    client_type: str = "web",
    request: Request | None = None,
    device_key: str | None = None,
) -> tuple[UserSession, str]:
    """Create a persisted UserSession (revoking prior CLI sessions if client_type=='cli') and return (session, jwt)."""
    raw_token = secrets.token_urlsafe(32)
    token_hash = hash_token(raw_token)
    user_agent = request.headers.get("user-agent") if request else None
    ip_address = None
    if request:
        forwarded = request.headers.get("x-forwarded-for")
        if forwarded:
            ip_address = forwarded.split(",")[0].strip()
        elif request.headers.get("x-real-ip"):
            ip_address = request.headers.get("x-real-ip").strip()
        elif request.client:
            ip_address = request.client.host
    expires_at = datetime.now(timezone.utc) + timedelta(days=settings.ACCESS_TOKEN_EXPIRE_DAYS)

    if client_type == "cli":
        await db.execute(
            update(UserSession)
            .where(
                UserSession.user_id == user.id,
                UserSession.client_type == "cli",
                UserSession.revoked_at.is_(None),
            )
            .values(revoked_at=datetime.now(timezone.utc))
        )

    session = UserSession(
        user_id=user.id,
        session_token_hash=token_hash,
        device_key=device_key or secrets.token_hex(32),
        client_type=client_type,
        user_agent=user_agent,
        ip_address=ip_address,
        expires_at=expires_at,
        last_used_at=datetime.now(timezone.utc),
    )
    user.last_login_at = datetime.now(timezone.utc)
    db.add(session)
    db.add(user)
    await db.commit()
    await db.refresh(session)

    jwt_token = create_access_token(user.id, session_id=session.id)
    return session, jwt_token

