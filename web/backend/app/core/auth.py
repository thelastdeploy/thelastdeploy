# web/backend/app/core/auth.py

from datetime import datetime, timezone
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import decode_token_payload, ensure_utc
from app.core.db import get_db
from app.models import User, UserSession

bearer_scheme = HTTPBearer(auto_error=False)


async def get_optional_session(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: AsyncSession = Depends(get_db),
) -> UserSession | None:
    if credentials is None:
        return None

    payload = decode_token_payload(credentials.credentials)
    if not payload:
        return None

    sid = payload.get("sid")
    if sid is None:
        return None

    try:
        session_id = int(sid)
    except (ValueError, TypeError):
        return None

    result = await db.execute(select(UserSession).where(UserSession.id == session_id))
    user_session = result.scalar_one_or_none()
    if user_session is None or user_session.revoked_at is not None:
        return None

    if ensure_utc(user_session.expires_at) < datetime.now(timezone.utc):
        return None

    user_session.last_used_at = datetime.now(timezone.utc)
    db.add(user_session)
    await db.commit()

    return user_session


async def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: AsyncSession = Depends(get_db),
) -> User:
    if credentials is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Not authenticated")

    payload = decode_token_payload(credentials.credentials)
    if not payload or "sub" not in payload:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid token")

    try:
        user_id = int(payload["sub"])
    except (ValueError, TypeError):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid token")

    sid = payload.get("sid")
    if sid is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid session")
    try:
        session_id = int(sid)
        s_result = await db.execute(select(UserSession).where(UserSession.id == session_id))
        user_session = s_result.scalar_one_or_none()
        if user_session is None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Session not found")
        if user_session.revoked_at is not None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Session has been revoked")
        if ensure_utc(user_session.expires_at) < datetime.now(timezone.utc):
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Session has expired")

        user_session.last_used_at = datetime.now(timezone.utc)
        db.add(user_session)
        await db.commit()
    except HTTPException:
        raise
    except Exception:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid session")

    result = await db.execute(select(User).where(User.id == user_id))
    user = result.scalar_one_or_none()
    if user is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="User not found")

    return user


async def get_optional_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: AsyncSession = Depends(get_db),
) -> User | None:
    if credentials is None:
        return None
    try:
        return await get_current_user(credentials, db)
    except HTTPException:
        return None

