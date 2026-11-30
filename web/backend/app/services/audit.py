# web/backend/app/services/audit.py

from sqlalchemy.ext.asyncio import AsyncSession
from app.models import AuditLog


async def log_audit_event(
    db: AsyncSession,
    action: str,
    entity_type: str,
    entity_id: str | None = None,
    actor_user_id: int | None = None,
    organization_id: int | None = None,
    metadata: dict | None = None,
) -> AuditLog:
    """Record an append-oriented security or organization audit event."""
    entry = AuditLog(
        organization_id=organization_id,
        actor_user_id=actor_user_id,
        action=action,
        entity_type=entity_type,
        entity_id=str(entity_id) if entity_id is not None else None,
        metadata_=metadata or {},
    )
    db.add(entry)
    await db.commit()
    return entry

