# web/backend/app/services/auth/oauth.py

import secrets
import httpx
from fastapi import HTTPException, Request, status
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import hash_password
from app.config import settings
from app.models import User
from app.schemas import GitHubLoginRequest, GoogleLoginRequest, TokenResponse
from app.services.auth.session import create_user_session
from app.services.org.roles import get_or_create_platform_membership


async def _provision_oauth_user(
    db: AsyncSession,
    email: str,
    suggested_username: str,
    request: Request,
) -> TokenResponse:
    """Find or create a verified user for OAuth login, ensure platform membership, and issue a session."""
    user = (await db.execute(select(User).where(func.lower(User.email) == email.strip().lower()))).scalar_one_or_none()

    if not user:
        final_username = suggested_username
        username_check = await db.execute(
            select(User).where(func.lower(User.username) == final_username.strip().lower())
        )
        if username_check.scalar_one_or_none():
            final_username = f"{final_username}_{secrets.token_hex(3).lower()}"

        user = User(
            email=email,
            username=final_username,
            password_hash=hash_password(secrets.token_urlsafe(32)),
            is_verified=True,
        )
        db.add(user)
        await db.commit()
        await db.refresh(user)
    elif not user.is_verified:
        user.is_verified = True
        db.add(user)
        await db.commit()
        await db.refresh(user)

    await get_or_create_platform_membership(user.id, db)
    await db.commit()

    session, token = await create_user_session(db, user, client_type="web", request=request)
    return TokenResponse(access_token=token, device_key=session.device_key)


async def authenticate_github_user(
    body: GitHubLoginRequest,
    request: Request,
    db: AsyncSession,
) -> TokenResponse:
    if settings.ENVIRONMENT.lower() == "development":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Google and GitHub sign in is disabled in local development.",
        )
    if not settings.GITHUB_CLIENT_ID or not settings.GITHUB_CLIENT_SECRET:
        raise HTTPException(
            status_code=status.HTTP_501_NOT_IMPLEMENTED,
            detail="GitHub OAuth is not configured on the server.",
        )

    async with httpx.AsyncClient() as client:
        token_response = await client.post(
            "https://github.com/login/oauth/access_token",
            headers={"Accept": "application/json"},
            json={
                "client_id": settings.GITHUB_CLIENT_ID,
                "client_secret": settings.GITHUB_CLIENT_SECRET,
                "code": body.code,
            },
            timeout=10.0,
        )
        if token_response.status_code != 200:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Failed to authenticate with GitHub.")

        token_data = token_response.json()
        github_access_token = token_data.get("access_token")
        if not github_access_token:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=token_data.get("error_description", "Invalid code or configuration."),
            )

        user_response = await client.get(
            "https://api.github.com/user",
            headers={"Authorization": f"Bearer {github_access_token}", "User-Agent": "DevLab-FastAPI"},
            timeout=10.0,
        )
        if user_response.status_code != 200:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Failed to retrieve GitHub profile info.")

        github_user = user_response.json()
        github_username = github_user.get("login")
        email = github_user.get("email")

        if not email:
            emails_response = await client.get(
                "https://api.github.com/user/emails",
                headers={"Authorization": f"Bearer {github_access_token}", "User-Agent": "DevLab-FastAPI"},
                timeout=10.0,
            )
            if emails_response.status_code == 200:
                emails_data = emails_response.json()
                primary_verified = next(
                    (e["email"] for e in emails_data if e.get("primary") and e.get("verified")),
                    None,
                )
                any_verified = next(
                    (e["email"] for e in emails_data if e.get("verified")),
                    None,
                )
                email = primary_verified or any_verified

        if not email:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Email address not found from GitHub profile. Please ensure you have a verified email on GitHub.",
            )

    return await _provision_oauth_user(db, email, github_username, request)


async def authenticate_google_user(
    body: GoogleLoginRequest,
    request: Request,
    db: AsyncSession,
) -> TokenResponse:
    if settings.ENVIRONMENT.lower() == "development":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Google and GitHub sign in is disabled in local development.",
        )
    if not settings.GOOGLE_CLIENT_ID or not settings.GOOGLE_CLIENT_SECRET:
        raise HTTPException(
            status_code=status.HTTP_501_NOT_IMPLEMENTED,
            detail="Google OAuth is not configured on the server.",
        )

    async with httpx.AsyncClient() as client:
        token_response = await client.post(
            "https://oauth2.googleapis.com/token",
            data={
                "code": body.code,
                "client_id": settings.GOOGLE_CLIENT_ID,
                "client_secret": settings.GOOGLE_CLIENT_SECRET,
                "redirect_uri": body.redirect_uri,
                "grant_type": "authorization_code",
            },
            timeout=10.0,
        )
        token_data = token_response.json()
        google_access_token = token_data.get("access_token")
        if not google_access_token:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=token_data.get("error_description", "Invalid code or configuration."),
            )

        profile_response = await client.get(
            "https://www.googleapis.com/oauth2/v2/userinfo",
            headers={"Authorization": f"Bearer {google_access_token}"},
            timeout=10.0,
        )
        if profile_response.status_code != 200:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Failed to retrieve Google profile info.")

        google_user = profile_response.json()
        email = google_user.get("email")
        google_name = google_user.get("name") or google_user.get("given_name", "")

    if not email:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Email address not found from Google profile.")

    base_username = (google_name or email.split("@")[0]).replace(" ", "").lower()[:40]
    return await _provision_oauth_user(db, email, base_username, request)

