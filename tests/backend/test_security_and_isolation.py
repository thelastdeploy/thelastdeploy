import asyncio
import unittest
from types import SimpleNamespace

from fastapi import HTTPException
from starlette.requests import Request
from sqlalchemy import select

from app.models import Lab, Organization

from app.core.rate_limit import rate_limit


def _make_request(ip: str = "127.0.0.1") -> Request:
    scope = {
        "type": "http",
        "method": "POST",
        "path": "/login",
        "headers": [],
        "client": (ip, 12345),
    }
    return Request(scope)


class TestRateLimiter(unittest.TestCase):
    def test_rate_limit_blocks_after_max_requests(self):
        dep = rate_limit("test-scope-unique", max_requests=2, window_seconds=60)
        req = _make_request("10.0.0.99")

        async def _run():
            await dep(req)
            await dep(req)
            with self.assertRaises(HTTPException) as ctx:
                await dep(req)
            self.assertEqual(ctx.exception.status_code, 429)

        asyncio.run(_run())


class TestSecurityBoundaries:
    async def test_unauthenticated_results_passed_rejected(self, client, db):
        # Results look up the lab before checking the session.
        owner = await db.scalar(
            select(Organization.id).where(Organization.type == "platform")
        )
        db.add(Lab(id="dkr-run-hello", title="Hello", owner_organization_id=owner))
        await db.flush()
        resp = await client.post(
            "/results",
            json={
                "lab_id": "dkr-run-hello",
                "section_id": "fundamentals",
                "passed": True,
                "output": "ok",
            },
        )
        assert resp.status_code == 401

    async def test_unknown_org_slug_not_silent_fallback(self, client):
        resp = await client.get(
            "/modules",
            headers={"X-Organization-Slug": "nonexistent-org-99999"},
        )
        assert resp.status_code == 404

    async def test_builder_delete_requires_auth(self, client):
        resp = await client.delete(
            "/builder/modules/docker-fundamentals",
        )
        assert resp.status_code in (400, 401)

    async def test_builder_submit_requires_auth(self, client):
        resp = await client.post(
            "/builder/modules/docker-fundamentals/submit",
        )
        assert resp.status_code in (400, 401)

    def test_docs_default_in_production(self):
        from app.config import Settings

        prod_like = Settings(
            DATABASE_URL="postgresql+asyncpg://x:x@localhost/x",
            SECRET_KEY="x",
            ENVIRONMENT="production",
        )
        assert prod_like.ENABLE_DOCS is None
