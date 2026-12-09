# web/backend/app/routers/onboarding.py

import logging
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, status, BackgroundTasks, Request
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import func, select

from app.dependencies import get_db, get_request_organization
from app.models import (
    User,
    UserSession,
    Organization,
    OrganizationInvitation,
    OrganizationAccessRequest,
    Cohort,
    LearningPath,
)
from app.schemas import (
    OrganizationPublicInfoResponse,
    AccessRequestCreate,
    InvitationVerifyRequest,
    InvitationVerifyResponse,
    InvitationRedeemRequest,
    OnboardingCompleteSetupRequest,
    TokenResponse,
    MessageResponse,
)
from app.auth import ensure_utc, hash_password, decode_token_payload
from app.routers.auth import _create_session
from app.settings.service import SettingsService
from app.email import send_invitation_email
from app.config import settings
from app.services import log_audit_event
from app.onboarding.service import (
    create_access_request,
    resolve_invitation_by_token_or_code,
    create_onboarding_token,
    decode_onboarding_token,
    ensure_organization_and_cohort_membership,
)

router = APIRouter(prefix="/onboarding", tags=["onboarding"])
logger = logging.getLogger(__name__)


@router.get("/organization-info", response_model=OrganizationPublicInfoResponse)
async def get_organization_info(
    organization: Organization = Depends(get_request_organization),
    db: AsyncSession = Depends(get_db),
):
    """
    Publicly returns the resolved organization's identity, verified domains,
    and configured access approval mode.
    """
    settings_service = SettingsService()
    approval_mode = await settings_service.get_effective_setting_value(
        db, organization.id, "onboarding.access_approval_mode"
    )
    enforce_domain = await settings_service.get_effective_setting_value(
        db, organization.id, "security.enforce_domain_match"
    )
    mode = str(approval_mode).lower() if approval_mode else "automatic"

    return OrganizationPublicInfoResponse(
        id=organization.id,
        name=organization.name,
        slug=organization.slug,
        type=organization.type,
        domains=organization.domains or [],
        enforce_domain_match=bool(enforce_domain) if enforce_domain is not None else True,
        approval_mode=mode,
    )


@router.post("/access-request")
async def submit_access_request(
    body: AccessRequestCreate,
    background_tasks: BackgroundTasks,
    organization: Organization = Depends(get_request_organization),
    db: AsyncSession = Depends(get_db),
):
    """
    Submits an institutional domain-based access request.
    If 'automatic' mode is active, an individual invitation is generated and emailed immediately.
    If 'manual' mode is active, the request is queued for administrator review.
    """
    req, invitation, raw_token, mode = await create_access_request(
        db=db,
        organization_id=organization.id,
        email=body.email,
    )

    if mode == "automatic" and invitation and raw_token:
        # Build invitation URL
        subdomain_base = (
            f"http://{organization.slug}.org.localhost:9000"
            if settings.ENVIRONMENT.lower() == "development"
            else f"https://{organization.slug}.org.thelastdeploy.com"
        )
        invite_url = f"{subdomain_base}/join?token={raw_token}"
        send_invitation_email(
            email=invitation.email,
            org_name=organization.name,
            invite_url=invite_url,
            invite_code=invitation.invitation_code,
            cohort_name=None,
            expires_at=invitation.expires_at,
            background_tasks=background_tasks,
        )
        return {
            "status": "approved",
            "mode": "automatic",
            "detail": f"An individual single-use invitation code and link have been emailed to {body.email}.",
        }

    return {
        "status": "pending",
        "mode": "manual",
        "detail": f"Access request submitted. An administrator for {organization.name} will review your application.",
    }


@router.post("/invitations/verify", response_model=InvitationVerifyResponse)
async def verify_invitation(
    body: InvitationVerifyRequest,
    db: AsyncSession = Depends(get_db),
):
    """
    Verifies an invitation token or human-entered code without consuming it.
    Returns status, organization details, and whether password setup is required.
    """
    invitation = await resolve_invitation_by_token_or_code(
        db=db,
        token=body.token,
        code=body.code,
        for_update=False,
    )

    # Resolve organization & cohort & learning path details
    org = await db.scalar(select(Organization).where(Organization.id == invitation.organization_id))
    cohort_name = None
    if invitation.cohort_id:
        cohort = await db.scalar(select(Cohort).where(Cohort.id == invitation.cohort_id))
        if cohort:
            cohort_name = cohort.name

    learning_path_name = None
    if invitation.learning_path_id:
        lp = await db.scalar(select(LearningPath).where(LearningPath.id == invitation.learning_path_id))
        if lp:
            learning_path_name = lp.name

    # Check if recipient already exists as a global user
    user = await db.scalar(select(User).where(func.lower(User.email) == invitation.email.strip().lower()))
    is_existing = user is not None

    return InvitationVerifyResponse(
        valid=True,
        email=invitation.email,
        organization_name=org.name if org else "The Last Deploy",
        organization_slug=org.slug if org else "tld",
        cohort_name=cohort_name,
        learning_path_name=learning_path_name,
        expires_at=invitation.expires_at,
        is_existing_user=is_existing,
        requires_password_setup=not is_existing,
    )


@router.post("/invitations/redeem")
async def redeem_invitation(
    body: InvitationRedeemRequest,
    request: Request,
    db: AsyncSession = Depends(get_db),
):
    """
    Redeems an invitation atomically.
    - If caller is authenticated: enforces that authenticated email matches invitation recipient.
    - If recipient email exists in users: consumes invitation, creates org/cohort membership, establishes session.
    - If recipient email does NOT exist: generates restricted onboarding session token for password setup.
    """
    invitation = await resolve_invitation_by_token_or_code(
        db=db,
        token=body.token,
        code=body.code,
        for_update=True,
    )

    # Check if caller has an existing authenticated session
    auth_header = request.headers.get("Authorization")
    auth_user = None
    if auth_header and auth_header.startswith("Bearer "):
        token_str = auth_header[7:].strip()
        try:
            payload = decode_token_payload(token_str)
            if payload and "sub" in payload and payload.get("sid") is not None:
                user_id = int(payload["sub"])
                session_id = int(payload["sid"])
                user_session = await db.scalar(select(UserSession).where(UserSession.id == session_id))
                if (
                    user_session is not None
                    and user_session.revoked_at is None
                    and ensure_utc(user_session.expires_at) >= datetime.now(timezone.utc)
                ):
                    auth_user = await db.scalar(select(User).where(User.id == user_id))
        except Exception:
            pass

    if auth_user:
        # Authenticated user is accepting invitation -> enforce email match!
        if auth_user.email.strip().lower() != invitation.email.strip().lower():
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Authenticated email '{auth_user.email}' does not match invitation recipient '{invitation.email}'",
            )
        target_user = auth_user
    else:
        target_user = await db.scalar(select(User).where(func.lower(User.email) == invitation.email.strip().lower()))

    if not target_user:
        # Case A: New user -> issue short-lived onboarding token
        onboarding_token = create_onboarding_token(
            invitation_id=invitation.id,
            email=invitation.email,
            organization_id=invitation.organization_id,
        )
        return {
            "requires_password_setup": True,
            "onboarding_token": onboarding_token,
            "email": invitation.email,
            "organization_id": invitation.organization_id,
            "cohort_id": invitation.cohort_id,
        }

    # Case B: Existing user -> Redeem immediately and transition status atomically
    mem, cohort_mem = await ensure_organization_and_cohort_membership(
        db=db,
        organization_id=invitation.organization_id,
        user_id=target_user.id,
        cohort_id=invitation.cohort_id,
    )

    invitation.status = "accepted"
    invitation.redeemed_at = datetime.now(timezone.utc)
    invitation.redeemed_by_user_id = target_user.id
    db.add(invitation)

    await log_audit_event(
        db=db,
        action="invitation.redeemed",
        entity_type="organization_invitation",
        entity_id=str(invitation.id),
        actor_user_id=target_user.id,
        organization_id=invitation.organization_id,
        metadata={
            "email": invitation.email,
            "cohort_id": invitation.cohort_id,
            "user_id": target_user.id,
            "is_new_user": False,
        },
    )
    await db.commit()

    session, access_token = await _create_session(db, target_user, client_type="web", request=request)
    return {
        "status": "accepted",
        "requires_password_setup": False,
        "access_token": access_token,
        "device_key": session.device_key,
        "token_type": "bearer",
        "redirect_to": f"/dashboard?org={invitation.organization_id}",
    }


@router.post("/invitations/complete-setup")
async def complete_onboarding_setup(
    body: OnboardingCompleteSetupRequest,
    request: Request,
    db: AsyncSession = Depends(get_db),
):
    """
    Completes password setup for a new student invited to an organization or cohort.
    Consumes the restricted onboarding token and finalizes the invitation atomically.
    """
    payload = decode_onboarding_token(body.onboarding_token)
    invitation_id = payload["invitation_id"]
    email = payload["email"]
    organization_id = payload["organization_id"]

    # Lock invitation row
    invitation = await db.scalar(
        select(OrganizationInvitation)
        .where(OrganizationInvitation.id == invitation_id)
        .with_for_update()
    )
    if not invitation:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Invitation record not found")

    if invitation.status != "pending":
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Invitation has already been {invitation.status}",
        )

    if invitation.expires_at <= datetime.now(timezone.utc):
        invitation.status = "expired"
        db.add(invitation)
        await db.commit()
        raise HTTPException(status_code=status.HTTP_410_GONE, detail="Invitation has expired")

    # Check username availability
    cleaned_username = body.username.strip()
    if len(cleaned_username) < 3:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Username must be at least 3 characters")

    existing_username = await db.scalar(select(User).where(func.lower(User.username) == cleaned_username.lower()))
    if existing_username:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Username is already taken")

    # 1. Create global User
    user = User(
        email=email,
        username=cleaned_username,
        password_hash=hash_password(body.password),
        is_verified=True,  # Verified via invitation link possession
    )
    db.add(user)
    await db.flush()

    # 2. Create organization membership and cohort assignment
    mem, cohort_mem = await ensure_organization_and_cohort_membership(
        db=db,
        organization_id=organization_id,
        user_id=user.id,
        cohort_id=invitation.cohort_id,
    )

    # 3. Finalize invitation
    invitation.status = "accepted"
    invitation.redeemed_at = datetime.now(timezone.utc)
    invitation.redeemed_by_user_id = user.id
    db.add(invitation)

    await log_audit_event(
        db=db,
        action="invitation.redeemed",
        entity_type="organization_invitation",
        entity_id=str(invitation.id),
        actor_user_id=user.id,
        organization_id=organization_id,
        metadata={
            "email": email,
            "cohort_id": invitation.cohort_id,
            "user_id": user.id,
            "is_new_user": True,
        },
    )
    await db.commit()
    await db.refresh(user)

    session, access_token = await _create_session(db, user, client_type="web", request=request)
    return {
        "status": "accepted",
        "requires_password_setup": False,
        "access_token": access_token,
        "device_key": session.device_key,
        "token_type": "bearer",
        "redirect_to": f"/dashboard?org={organization_id}",
    }
