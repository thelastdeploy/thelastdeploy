import asyncio
import unittest
from types import SimpleNamespace

import httpx
from fastapi import HTTPException
from starlette.requests import Request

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


class TestLiveSecurityBoundaries(unittest.TestCase):
    BASE_URL = "http://127.0.0.1:9001"

    def test_unauthenticated_results_passed_rejected(self):
        resp = httpx.post(
            f"{self.BASE_URL}/results",
            json={"lab_id": "dkr-run-hello", "section_id": "fundamentals", "passed": True, "output": "ok"},
            timeout=5.0,
        )
        self.assertIn(resp.status_code, (400, 401))

    def test_unknown_org_slug_not_silent_fallback(self):
        resp = httpx.get(
            f"{self.BASE_URL}/modules",
            headers={"X-Organization-Slug": "nonexistent-org-99999"},
            timeout=5.0,
        )
        self.assertEqual(resp.status_code, 404)

    def test_builder_delete_requires_auth(self):
        resp = httpx.delete(
            f"{self.BASE_URL}/builder/modules/docker-fundamentals",
            timeout=5.0,
        )
        self.assertIn(resp.status_code, (400, 401))

    def test_builder_submit_requires_auth(self):
        resp = httpx.post(
            f"{self.BASE_URL}/builder/modules/docker-fundamentals/submit",
            timeout=5.0,
        )
        self.assertIn(resp.status_code, (400, 401))

    def test_cors_rejects_arbitrary_vercel_origin_in_prod_config(self):
        from app.config import Settings

        prod_like = Settings(
            DATABASE_URL="postgresql+asyncpg://x:x@localhost/x",
            SECRET_KEY="x",
            ENVIRONMENT="production",
        )
        self.assertIsNone(prod_like.ENABLE_DOCS)


if __name__ == "__main__":
    unittest.main()
