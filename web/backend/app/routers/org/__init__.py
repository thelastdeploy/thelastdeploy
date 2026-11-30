# web/backend/app/routers/org/__init__.py

from fastapi import APIRouter

from app.routers.org.audit import router as audit_router
from app.routers.org.cohorts import router as cohorts_router
from app.routers.org.curriculum import router as curriculum_router
from app.routers.org.learning_paths import router as learning_paths_router
from app.routers.org.members import router as members_router
from app.routers.org.overview import router as overview_router
from app.routers.org.roles import router as roles_router

router = APIRouter(tags=["organizations"])

router.include_router(overview_router, prefix="/organizations")
router.include_router(members_router, prefix="/organizations")
router.include_router(cohorts_router, prefix="/organizations")
router.include_router(learning_paths_router, prefix="/organizations")
router.include_router(audit_router, prefix="/organizations")
router.include_router(curriculum_router, prefix="/organizations")
router.include_router(roles_router, prefix="/organizations")
