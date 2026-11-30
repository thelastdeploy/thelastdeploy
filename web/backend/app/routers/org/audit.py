# web/backend/app/routers/org/audit.py

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import get_current_organization, get_db, require_any_permission
from app.models import AuditLog, Organization, OrganizationMembership, User
from app.schemas import AuditLogResponse

router = APIRouter()


@router.get("/{org_slug}/audit-logs", response_model=list[AuditLogResponse])
async def list_organization_audit_logs(
    org_slug: str,
    limit: int = 50,
    offset: int = 0,
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    db: AsyncSession = Depends(get_db),
    _perm: OrganizationMembership = Depends(require_any_permission("audit.view", "members.manage")),
):
    """List audit events for the organization (requires 'audit.view' or 'members.manage' permission)."""
    organization, _ = org_and_mem
    stmt = (
        select(AuditLog, User.username)
        .outerjoin(User, AuditLog.actor_user_id == User.id)
        .where(AuditLog.organization_id == organization.id)
        .order_by(AuditLog.created_at.desc())
        .limit(min(limit, 100))
        .offset(offset)
    )
    rows = (await db.execute(stmt)).all()

    return [
        AuditLogResponse(
            id=log.id,
            organization_id=log.organization_id,
            actor_user_id=log.actor_user_id,
            actor_username=username or "System",
            action=log.action,
            entity_type=log.entity_type,
            entity_id=log.entity_id,
            metadata=log.metadata_ or {},
            created_at=log.created_at,
        )
        for log, username in rows
    ]

