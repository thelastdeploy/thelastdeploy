# web/backend/app/routers/results.py

import hashlib
import hmac
import logging
from datetime import timezone
from fastapi import APIRouter, Depends, HTTPException, status, Request
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from app.dependencies import get_db, get_optional_user, get_optional_session
from app.models import Lab, LabProgress, Module, Section, User, UserSession, Organization, OrganizationMembership
from app.services.curriculum.catalog import (
    get_visible_org_ids as _get_visible_org_ids,
    resolve_learner_module_scope as _resolve_learner_module_scope,
)
from app.services.curriculum.helpers import ACTIVE_MODULE_STATUSES, VERIFIED_MODULE_STATUSES
from app.schemas import ResultRequest, ResultResponse
from app.services import (
    recalculate_and_update_user_xp,
    get_or_create_platform_membership,
    get_organizations_using_content,
    recalculate_membership_xp,
)

router = APIRouter()
logger = logging.getLogger(__name__)


def _verify_signature(body: ResultRequest, device_key: str) -> bool:
    """
    Verify HMAC-SHA256 signature using the user's per-device key.
    Payload format: lab_id:section_id:passed:output:validator_hash:timestamp (RFC3339 UTC)
    """
    if not body.signature or not body.ran_at:
        return False

    timestamp = body.ran_at.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    passed_str = "true" if body.passed else "false"
    output_str = body.output or ""
    validator_hash_str = body.validator_hash or ""

    payload = f"{body.lab_id}:{body.section_id}:{passed_str}:{output_str}:{validator_hash_str}:{timestamp}"

    expected = hmac.new(
        device_key.encode(),
        payload.encode(),
        hashlib.sha256,
    ).hexdigest()

    return hmac.compare_digest(expected, body.signature)


@router.post("/results", response_model=ResultResponse)
async def submit_result(
    body: ResultRequest,
    request: Request,
    db: AsyncSession = Depends(get_db),
    current_user: User | None = Depends(get_optional_user),
    current_session: UserSession | None = Depends(get_optional_session),
):
    # 1. Look up lab and verify workspace access
    visible_org_ids = await _get_visible_org_ids(request, db, current_user)
    if current_user:
        allow_unverified, allowed_mod_ids = await _resolve_learner_module_scope(db, current_user, visible_org_ids)
        if allowed_mod_ids is not None and not allowed_mod_ids:
            raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Lab is not accessible in active workspace")
        allowed_statuses = ACTIVE_MODULE_STATUSES if allow_unverified else VERIFIED_MODULE_STATUSES
        sec = (await db.execute(select(Section).where(Section.labs.contains([body.lab_id])))).scalars().first()
        mod = None
        if sec:
            mod_stmt = select(Module).where(
                Module.sections.contains([sec.id]),
                Module.owner_organization_id.in_(visible_org_ids),
                Module.status.in_(allowed_statuses),
            )
            if allowed_mod_ids is not None:
                mod_stmt = mod_stmt.where(Module.id.in_(allowed_mod_ids))
            mod = (await db.execute(mod_stmt)).scalars().first()
        if not mod:
            raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Lab is not accessible in active workspace")

    lab = (
        await db.execute(
            select(Lab).where(
                Lab.id == body.lab_id,
                Lab.owner_organization_id.in_(visible_org_ids),
            )
        )
    ).scalars().first()
    if not lab:
        platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))
        if platform_org_id:
            lab = (
                await db.execute(
                    select(Lab).where(
                        Lab.id == body.lab_id,
                        Lab.owner_organization_id == platform_org_id,
                    )
                )
            ).scalars().first()
    if not lab:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lab not found")

    # 1.5. Validator hash verification
    if lab.validator_hash:
        if not body.validator_hash or body.validator_hash != lab.validator_hash:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Validator script mismatch. The local validator script has been modified or is out of date. Please run 'tld sync' to update.",
            )

    # 2. Signature verification — mandatory for passing submissions
    if body.passed or body.signature:
        if not current_user:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Authentication required to submit lab results",
            )
        if not body.signature:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Result signature is required — please run 'tld check' with a signed CLI session",
            )
        signing_key = current_session.device_key if current_session and current_session.device_key else None
        if not signing_key and current_user:
            s_stmt = (
                select(UserSession.device_key)
                .where(
                    UserSession.user_id == current_user.id,
                    UserSession.revoked_at.is_(None),
                    UserSession.device_key.isnot(None),
                )
                .order_by(UserSession.created_at.desc())
                .limit(1)
            )
            s_res = await db.execute(s_stmt)
            signing_key = s_res.scalar_one_or_none()

        if not signing_key:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="No device key found — please log in again with tld login",
            )
        if not _verify_signature(body, signing_key):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid signature",
            )

    # 3. If not passed, return early — no completion, no XP awarded, no attempt history
    if not body.passed:
        return ResultResponse(xp_awarded=0)

    # 4. Unauthenticated — return XP value but don't persist
    if not current_user:
        return ResultResponse(xp_awarded=lab.xp)

    # 5. Determine which organizations use this lab entity
    using_org_ids = await get_organizations_using_content(db, lab_id=body.lab_id)
    if not using_org_ids:
        using_org_ids.add(lab.owner_organization_id)

    # 6. Find all active memberships of current_user in organizations that use this lab
    eligible_memberships = (await db.scalars(
        select(OrganizationMembership).where(
            OrganizationMembership.user_id == current_user.id,
            OrganizationMembership.organization_id.in_(using_org_ids),
            OrganizationMembership.status != "removed",
        )
    )).all()

    if not eligible_memberships:
        # Check if platform org uses it and ensure user has platform membership
        plat_org = await db.scalar(
            select(Organization).where((Organization.type == "platform") | (Organization.slug == "tld"))
        )
        if plat_org and plat_org.id in using_org_ids:
            default_mem = await get_or_create_platform_membership(current_user.id, db)
            await db.flush()
            eligible_memberships = [default_mem]

    any_new_completion = False

    # 7. Record progress only for eligible memberships where not already completed
    for mem in eligible_memberships:
        existing = await db.scalar(
            select(LabProgress.id).where(
                LabProgress.organization_membership_id == mem.id,
                LabProgress.lab_id == body.lab_id,
            )
        )
        if not existing:
            db.add(LabProgress(
                organization_membership_id=mem.id,
                lab_id=body.lab_id,
                xp_awarded=lab.xp,
            ))
            any_new_completion = True

    await db.flush()

    # 8. Recalculate independent verified and unverified XP for all eligible memberships
    for mem in eligible_memberships:
        await recalculate_membership_xp(mem.id, db)

    await db.commit()
    logger.info("Lab completed: user=%s lab=%s xp=%d (propagated across %d memberships)", 
                current_user.id, body.lab_id, lab.xp, len(eligible_memberships))

    return ResultResponse(xp_awarded=lab.xp if any_new_completion else 0)
