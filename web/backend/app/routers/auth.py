# web/backend/app/routers/auth.py

import secrets
import string
from datetime import datetime, timedelta, timezone
from fastapi import APIRouter, Depends, HTTPException, status, BackgroundTasks, Request
from fastapi.responses import JSONResponse
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import func, select, or_, update
from app.config import settings
from app.core import get_db, get_current_user, get_optional_session
from app.core.rate_limit import rate_limit
from app.models import User, CLIDeviceAuth, UserSession, Organization, OrganizationMembership, Role
from app.auth import hash_password, verify_password, ensure_utc, hash_token
from app.onboarding.service import extract_subdomain_org_slug
from app.schemas import (
    RegisterRequest,
    LoginRequest,
    TokenResponse,
    VerifyEmailRequest,
    ForgotPasswordRequest,
    ResetPasswordRequest,
    ResendVerificationRequest,
    MessageResponse,
    CLIDeviceCodeResponse,
    CLIAuthorizeRequest,
    CLITokenRequest,
    GitHubLoginRequest,
    GoogleLoginRequest,
    SessionResponse,
)
from app.email import send_verification_email, send_reset_password_email
from app.services import get_or_create_platform_membership
from app.services.auth.oauth import authenticate_github_user, authenticate_google_user
from app.services.auth.session import create_user_session as _create_session

router = APIRouter()


@router.post(
    "/register",
    response_model=MessageResponse,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(rate_limit("register", max_requests=10, window_seconds=60))],
)
async def register(
    body: RegisterRequest,
    background_tasks: BackgroundTasks,
    request: Request,
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(User).where(
            (func.lower(User.email) == body.email.strip().lower())
            | (func.lower(User.username) == body.username.strip().lower())
        )
    )
    existing = result.scalar_one_or_none()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email or username already registered",
        )

    verification_token = secrets.token_urlsafe(32)
    verification_token_expires_at = datetime.now(timezone.utc) + timedelta(hours=24)
    user = User(
        email=body.email,
        username=body.username,
        password_hash=hash_password(body.password),
        is_verified=False,
        verification_token=verification_token,
        verification_token_expires_at=verification_token_expires_at,
    )
    db.add(user)
    await db.flush()

    # Resolve organization context for registration
    org_id_header = request.headers.get("x-organization-id")
    org_slug_header = request.headers.get("x-organization-slug") or request.headers.get("x-organization")
    host = request.headers.get("x-forwarded-host") or request.headers.get("host")
    subdomain_slug = extract_subdomain_org_slug(host)

    target_org = None
    if org_id_header:
        try:
            target_org = await db.scalar(select(Organization).where(Organization.id == int(org_id_header)))
        except ValueError:
            pass
    elif org_slug_header:
        target_org = await db.scalar(select(Organization).where(Organization.slug == org_slug_header.strip()))
    elif subdomain_slug:
        target_org = await db.scalar(select(Organization).where(Organization.slug == subdomain_slug))

    if target_org and target_org.status == "suspended":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This organization is currently suspended and cannot accept new registrations.",
        )

    if not target_org or target_org.type == "platform":
        # Root / Platform Registration (thelastdeploy.com)
        await get_or_create_platform_membership(user.id, db)
    else:
        # Institutional Registration: Enforce domain check if setting is enabled
        from app.settings.service import SettingsService
        settings_service = SettingsService()
        enforce_domain = await settings_service.get_effective_setting_value(
            db, target_org.id, "security.enforce_domain_match"
        )
        if enforce_domain and target_org.domains:
            email_domain = body.email.split("@")[-1].lower()
            valid_domains = [d.lower().strip() for d in target_org.domains]
            if email_domain not in valid_domains:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail=f"Please use an authorized {target_org.name} email address.",
                )

        from app.services import resolve_default_org_role
        learner_role = await resolve_default_org_role(db, target_org.id, preferred_slug="learner")
        if not learner_role:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="Organization has no roles configured.",
            )
        mem = OrganizationMembership(
            organization_id=target_org.id,
            user_id=user.id,
            role_id=learner_role.id,
            status="active",
            total_xp=0,
            unverified_xp=0,
        )
        db.add(mem)
        await db.flush()

    await db.commit()
    await db.refresh(user)

    send_verification_email(user.email, verification_token, background_tasks)

    return MessageResponse(detail="Verification email sent. Please check your inbox.")


@router.get("/check-username")
async def check_username(username: str, db: AsyncSession = Depends(get_db)):
    normalized = username.strip()
    if len(normalized) < 3:
        return {"available": False, "detail": "Username must be at least 3 characters."}
    result = await db.execute(select(User).where(func.lower(User.username) == normalized.lower()))
    exists = result.scalar_one_or_none() is not None
    return {"available": not exists}


@router.post(
    "/login",
    response_model=TokenResponse,
    dependencies=[Depends(rate_limit("login", max_requests=15, window_seconds=60))],
)
async def login(body: LoginRequest, request: Request, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(User).where(func.lower(User.email) == body.email.strip().lower()))
    user = result.scalar_one_or_none()

    if user is None or not verify_password(body.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )

    if not user.is_verified:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Please verify your email address before logging in.",
        )

    session, token = await _create_session(db, user, client_type="web", request=request)
    return TokenResponse(access_token=token, device_key=session.device_key)


@router.post(
    "/verify-email",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit("verify-email", max_requests=15, window_seconds=60))],
)
async def verify_email(body: VerifyEmailRequest, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(User).where(User.verification_token == body.token))
    user = result.scalar_one_or_none()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired verification token.",
        )

    if user.verification_token_expires_at and ensure_utc(user.verification_token_expires_at) < datetime.now(timezone.utc):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Verification token has expired. Please request a new verification email.",
        )

    user.is_verified = True
    user.verification_token = None
    user.verification_token_expires_at = None
    db.add(user)
    await db.commit()

    return MessageResponse(detail="Email verified successfully. You can now log in.")


@router.post(
    "/forgot-password",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit("forgot-password", max_requests=5, window_seconds=60))],
)
async def forgot_password(
    body: ForgotPasswordRequest,
    background_tasks: BackgroundTasks,
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(select(User).where(func.lower(User.email) == body.email.strip().lower()))
    user = result.scalar_one_or_none()

    if user:
        reset_token = secrets.token_urlsafe(32)
        user.reset_token = reset_token
        # Store UTC-aware time for database
        user.reset_token_expires_at = datetime.now(timezone.utc) + timedelta(minutes=15)
        db.add(user)
        await db.commit()

        send_reset_password_email(user.email, reset_token, background_tasks)

    # Return standard response to avoid user enumeration
    return MessageResponse(
        detail="If the email is registered, a password reset link has been sent."
    )


@router.post(
    "/reset-password",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit("reset-password", max_requests=10, window_seconds=60))],
)
async def reset_password(body: ResetPasswordRequest, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(User).where(User.reset_token == body.token))
    user = result.scalar_one_or_none()

    if not user or not user.reset_token_expires_at:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired reset token.",
        )

    expires_at = ensure_utc(user.reset_token_expires_at)

    now_compare = datetime.now(timezone.utc)

    if expires_at < now_compare:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password reset token has expired.",
        )

    user.password_hash = hash_password(body.password)
    user.reset_token = None
    user.reset_token_expires_at = None

    # Invalidate all active sessions upon password reset
    await db.execute(
        update(UserSession)
        .where(UserSession.user_id == user.id, UserSession.revoked_at.is_(None))
        .values(revoked_at=datetime.now(timezone.utc))
    )

    db.add(user)
    await db.commit()

    return MessageResponse(detail="Password has been reset successfully. You can now log in.")


@router.post(
    "/resend-verification",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit("resend-verification", max_requests=5, window_seconds=60))],
)
async def resend_verification(
    body: ResendVerificationRequest,
    background_tasks: BackgroundTasks,
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(select(User).where(func.lower(User.email) == body.email.strip().lower()))
    user = result.scalar_one_or_none()

    if not user:
        return MessageResponse(detail="Verification email sent if user is not already verified.")

    if user.is_verified:
        return MessageResponse(detail="This account is already verified.")

    verification_token = secrets.token_urlsafe(32)
    user.verification_token = verification_token
    user.verification_token_expires_at = datetime.now(timezone.utc) + timedelta(hours=24)
    db.add(user)
    await db.commit()

    send_verification_email(user.email, verification_token, background_tasks)

    return MessageResponse(detail="Verification email sent. Please check your inbox.")


@router.post("/cli/device-code", response_model=CLIDeviceCodeResponse)
async def cli_device_code(db: AsyncSession = Depends(get_db)):
    device_code = secrets.token_urlsafe(32)
    
    # Generate user_code (XXXX-XXXX format) avoiding ambiguous characters
    chars = "".join(c for c in string.ascii_uppercase + string.digits if c not in "IO01")
    code = "".join(secrets.choice(chars) for _ in range(8))
    user_code = f"{code[:4]}-{code[4:]}"
    
    expires_at = datetime.now(timezone.utc) + timedelta(minutes=5)
    device_code_hash = hash_token(device_code)

    device_auth = CLIDeviceAuth(
        device_code=device_code,
        device_code_hash=device_code_hash,
        user_code=user_code,
        expires_at=expires_at,
        status="pending",
    )
    db.add(device_auth)
    await db.commit()
    
    from app.config import settings
    verification_uri = f"{settings.FRONTEND_URL}/cli/verify"
    
    return CLIDeviceCodeResponse(
        device_code=device_code,
        user_code=user_code,
        verification_uri=verification_uri,
        expires_in=300,
        interval=3,
    )


@router.post(
    "/cli/authorize",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit("cli-authorize", max_requests=20, window_seconds=60))],
)
async def cli_authorize(
    body: CLIAuthorizeRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    normalized_code = body.user_code.strip().upper()
    
    result = await db.execute(
        select(CLIDeviceAuth).where(CLIDeviceAuth.user_code == normalized_code)
    )
    device_auth = result.scalar_one_or_none()
    
    if not device_auth:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid user authorization code.",
        )
        
    expires_at = ensure_utc(device_auth.expires_at)
        
    if expires_at < datetime.now(timezone.utc):
        device_auth.status = "expired"
        db.add(device_auth)
        await db.commit()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="This authorization code has expired.",
        )
        
    if device_auth.status != "pending":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"This authorization code has already been processed (status: {device_auth.status}).",
        )
        
    if body.action == "deny":
        device_auth.user_id = current_user.id
        device_auth.status = "denied"
        db.add(device_auth)
        await db.commit()
        return MessageResponse(detail="CLI authorization was denied.")

    device_auth.user_id = current_user.id
    device_auth.status = "authorized"
    db.add(device_auth)
    await db.commit()
    
    return MessageResponse(
        detail="CLI successfully authorized. You can return to your terminal."
    )


@router.post(
    "/cli/token",
    dependencies=[Depends(rate_limit("cli-token", max_requests=60, window_seconds=60))],
)
async def cli_token(body: CLITokenRequest, request: Request, db: AsyncSession = Depends(get_db)):
    dev_hash = hash_token(body.device_code)
    result = await db.execute(
        select(CLIDeviceAuth).where(
            or_(
                CLIDeviceAuth.device_code_hash == dev_hash,
                CLIDeviceAuth.device_code == body.device_code,
            )
        )
    )
    device_auth = result.scalar_one_or_none()
    
    if not device_auth:
        return JSONResponse(
            status_code=400,
            content={"error": "invalid_grant", "error_description": "Device code not found."}
        )
        
    expires_at = ensure_utc(device_auth.expires_at)
        
    if expires_at < datetime.now(timezone.utc):
        if device_auth.status == "pending":
            device_auth.status = "expired"
            db.add(device_auth)
            await db.commit()
        return JSONResponse(
            status_code=400,
            content={"error": "expired_token", "error_description": "The device code has expired."}
        )
        
    if device_auth.status == "expired":
        return JSONResponse(
            status_code=400,
            content={"error": "expired_token", "error_description": "The device code has expired."}
        )

    if device_auth.status == "denied":
        return JSONResponse(
            status_code=400,
            content={"error": "access_denied", "error_description": "User denied the authorization request."}
        )
        
    if device_auth.status == "pending":
        return JSONResponse(
            status_code=400,
            content={"error": "authorization_pending", "error_description": "Authorization is pending."}
        )
        
    if device_auth.status == "completed":
        return JSONResponse(
            status_code=400,
            content={"error": "invalid_grant", "error_description": "Device code already used."}
        )
        
    if device_auth.status == "authorized":
        user_result = await db.execute(select(User).where(User.id == device_auth.user_id))
        user = user_result.scalar_one_or_none()
        
        if not user:
            return JSONResponse(
                status_code=400,
                content={"error": "invalid_grant", "error_description": "User not found."}
            )
            
        session, token = await _create_session(db, user, client_type="cli", request=request)
        device_auth.status = "completed"
        db.add(device_auth)
        await db.commit()

        return {
            "access_token": token,
            "token_type": "bearer",
            "device_key": session.device_key,
        }


# --- User Session Management Endpoints ---

@router.get("/sessions", response_model=list[SessionResponse])
async def list_sessions(
    current_user: User = Depends(get_current_user),
    current_session: UserSession | None = Depends(get_optional_session),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(UserSession)
        .where(UserSession.user_id == current_user.id, UserSession.revoked_at.is_(None))
        .order_by(UserSession.created_at.desc())
    )
    sessions = result.scalars().all()
    current_sid = current_session.id if current_session else None
    return [
        SessionResponse(
            id=s.id,
            client_type=s.client_type,
            user_agent=s.user_agent,
            ip_address=s.ip_address,
            created_at=s.created_at,
            expires_at=s.expires_at,
            last_used_at=s.last_used_at,
            is_current=(s.id == current_sid),
        )
        for s in sessions
    ]


@router.delete("/sessions/{session_id}", response_model=MessageResponse)
async def revoke_session(
    session_id: int,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(UserSession).where(
            UserSession.id == session_id,
            UserSession.user_id == current_user.id,
        )
    )
    session = result.scalar_one_or_none()
    if not session:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Session not found")

    session.revoked_at = datetime.now(timezone.utc)
    db.add(session)
    await db.commit()
    return MessageResponse(detail="Session revoked successfully.")


@router.post("/logout", response_model=MessageResponse)
async def logout(
    current_session: UserSession | None = Depends(get_optional_session),
    db: AsyncSession = Depends(get_db),
):
    if current_session:
        current_session.revoked_at = datetime.now(timezone.utc)
        db.add(current_session)
        await db.commit()
    return MessageResponse(detail="Logged out successfully.")


@router.post("/logout-all", response_model=MessageResponse)
async def logout_all(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    await db.execute(
        update(UserSession)
        .where(UserSession.user_id == current_user.id, UserSession.revoked_at.is_(None))
        .values(revoked_at=datetime.now(timezone.utc))
    )
    await db.commit()
    return MessageResponse(detail="All active sessions have been revoked.")


@router.post("/github", response_model=TokenResponse)
async def github_auth(body: GitHubLoginRequest, request: Request, db: AsyncSession = Depends(get_db)):
    return await authenticate_github_user(body, request, db)


@router.post("/google", response_model=TokenResponse)
async def google_auth(body: GoogleLoginRequest, request: Request, db: AsyncSession = Depends(get_db)):
    return await authenticate_google_user(body, request, db)