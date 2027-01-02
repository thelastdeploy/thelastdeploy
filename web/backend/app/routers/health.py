# web/backend/app/routers/health.py

import logging
import asyncio
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import text
from app.dependencies import get_db

router = APIRouter()
logger = logging.getLogger(__name__)
DB_CHECK_TIMEOUT_SECONDS = 2


@router.get("/health/ready")
async def health_ready(db: AsyncSession = Depends(get_db)):
    try:
        await asyncio.wait_for(db.execute(text("SELECT 1")), timeout=DB_CHECK_TIMEOUT_SECONDS)
    except Exception as exc:
        logger.warning("Readiness check failed: %r", exc)
        raise HTTPException(status_code=503, detail="Service not ready")
    return {"status": "ready"}
