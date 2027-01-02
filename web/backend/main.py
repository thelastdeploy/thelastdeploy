# web/backend/main.py

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.routers import (
    auth, modules, results, users, builder, health as health_router,
    analytics as analytics_router, org as organizations,
    settings as settings_router, onboarding, invitations,
    platform
)
from app.core.error import validation_error_handler, unhandled_error_middleware
from fastapi.exceptions import RequestValidationError


# Docs enabled in dev or when ENABLE_DOCS is explicitly True
enable_docs = settings.ENABLE_DOCS if settings.ENABLE_DOCS is not None else (settings.ENVIRONMENT == "development")
docs_url = "/docs" if enable_docs else None
redoc_url = "/redoc" if enable_docs else None
openapi_url = "/openapi.json" if enable_docs else None

app = FastAPI(
    title="The Last Deploy API",
    description="Backend for The Last Deploy DevOps practice platform",
    version="0.3.1",
    docs_url=docs_url,
    redoc_url=redoc_url,
    openapi_url=openapi_url,
)

cors_origins = list({
    origin.strip().rstrip("/")
    for origin in [
        settings.FRONTEND_URL,
        "https://app.thelastdeploy.com",
        "https://thelastdeploy.com",
        "http://localhost:9000",
        "http://127.0.0.1:9000",
        "http://localhost:3000",
        "http://localhost:3001",
    ]
    if origin
})

cors_origin_regex = (
    r"^https://([a-zA-Z0-9-]+\.)*thelastdeploy\.com$|^http://([a-zA-Z0-9-]+\.)*(localhost|127\.0\.0\.1)(:\d+)?$"
    if settings.ENVIRONMENT == "development"
    else r"^https://([a-zA-Z0-9-]+\.)*thelastdeploy\.com$"
)

# Registered before CORS so error responses still get CORS headers
app.middleware("http")(unhandled_error_middleware)

app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins,
    allow_origin_regex=cors_origin_regex,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.add_exception_handler(RequestValidationError, validation_error_handler)

app.include_router(auth.router, tags=["auth"])
app.include_router(modules.router, tags=["modules"])   # includes /labs/:id too
app.include_router(results.router, tags=["results"])
app.include_router(users.router, tags=["users"])
app.include_router(builder.router, tags=["builder"])
app.include_router(analytics_router.router, tags=["analytics"])
app.include_router(onboarding.router)
app.include_router(invitations.router)
app.include_router(settings_router.router)
app.include_router(settings_router.admin_router)
app.include_router(organizations.router)
app.include_router(platform.router)
app.include_router(health_router.router, tags=["health"])


@app.get("/")
async def root():
    return {
        "name": "The Last Deploy API",
        "status": "online",
        "version": "0.3.1",
        "health": "/health",
        "docs": docs_url,
    }


@app.api_route("/health", methods=["GET", "HEAD"])
async def health():
    return {"status": "ok"}


@app.get("/favicon.ico", include_in_schema=False)
async def favicon():
    from fastapi.responses import Response
    return Response(status_code=204)