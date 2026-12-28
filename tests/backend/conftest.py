import os
from datetime import datetime, timedelta, timezone

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy.engine import make_url
from sqlalchemy.ext.asyncio import AsyncSession

url = make_url(os.environ.get("DATABASE_URL") or "sqlite://")
if (os.getenv("ENVIRONMENT"), url.host, url.database) != (
    "test",
    "127.0.0.1",
    "tld_test",
):
    raise pytest.UsageError("Run tests/backend/run.sh to create a disposable database.")

from app.auth import create_access_token
from app.core.db import get_db
from app.database import engine
from app.models import Cohort, Organization, OrganizationMembership, User, UserSession
from app.services.org.roles import seed_default_org_roles
from main import app


@pytest.fixture
async def db():
    # Route handlers can commit their savepoints without committing the test.
    try:
        async with engine.connect() as connection:
            transaction = await connection.begin()
            try:
                async with AsyncSession(
                    bind=connection,
                    expire_on_commit=False,
                    join_transaction_mode="create_savepoint",
                ) as session:
                    yield session
            finally:
                await transaction.rollback()
    finally:
        await engine.dispose()


@pytest.fixture
async def client(db):
    async def test_session():
        yield db

    previous = app.dependency_overrides.copy()
    app.dependency_overrides[get_db] = test_session
    try:
        async with AsyncClient(
            transport=ASGITransport(app=app), base_url="http://test"
        ) as http:
            yield http
    finally:
        app.dependency_overrides.clear()
        app.dependency_overrides.update(previous)


@pytest.fixture
async def organizations(db):
    now = datetime.now(timezone.utc)
    orgs = {}
    for slug in ("north", "south"):
        org = Organization(name=slug.title(), slug=slug, type="company")
        db.add(org)
        await db.flush()
        db.add(
            Cohort(
                organization_id=org.id,
                name=slug,
                starts_at=now,
                ends_at=now + timedelta(days=7),
            )
        )
        orgs[slug] = org
    await db.flush()
    return orgs


@pytest.fixture
async def members(db, organizations):
    org = organizations["north"]
    roles = await seed_default_org_roles(db, org.id)
    headers = {}
    for name, role in (("manager", "admin"), ("learner", "learner")):
        user = User(
            username=name,
            email=f"{name}@example.org",
            password_hash="unused",
            is_verified=True,
        )
        db.add(user)
        await db.flush()
        db.add(
            OrganizationMembership(
                organization_id=org.id,
                user_id=user.id,
                role_id=roles[role].id,
                status="active",
            )
        )
        session = UserSession(
            user_id=user.id,
            session_token_hash=name,
            client_type="web",
            expires_at=datetime.now(timezone.utc) + timedelta(hours=1),
        )
        db.add(session)
        await db.flush()
        headers[name] = {
            "Authorization": f"Bearer {create_access_token(user.id, session.id)}"
        }
    return headers
