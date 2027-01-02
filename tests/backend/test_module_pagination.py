from unittest.mock import AsyncMock

import pytest

from app.models import Module
from app.routers import modules


async def test_module_pages_respect_scope_and_filters(client, db, organizations, monkeypatch):
    north = organizations["north"].id
    monkeypatch.setattr(modules, "_get_visible_org_ids", AsyncMock(return_value=[north]))
    scope = AsyncMock(return_value=(False, None))
    monkeypatch.setattr(modules, "_resolve_learner_module_scope", scope)
    for name in ("b", "a", "other", "hard", "hidden", "extra"):
        db.add(Module(
            id=name,
            title="Docker" if name != "extra" else "Linux",
            description="100% ready" if name == "b" else "1000 ready",
            topic="linux" if name == "other" else "docker",
            difficulty="advanced" if name == "hard" else "foundational",
            owner_organization_id=organizations["south"].id if name == "hidden" else north,
            status="verified",
        ))
    await db.flush()

    async def fetch(**params):
        response = await client.get("/modules", params=params)
        assert response.status_code == 200, response.text
        data = response.json()
        return data["total"], [row["id"] for row in data["modules"]]

    total, ids = await fetch()
    assert total == 5 and set(ids) == {"a", "b", "other", "hard", "extra"}
    filters = dict(limit=1, topic="docker", difficulty="foundational", search="DOCKER")
    assert await fetch(**filters) == (2, ["a"])
    assert await fetch(**filters, offset=1) == (2, ["b"])
    assert await fetch(**filters, offset=2) == (2, [])
    assert await fetch(search="% READY") == (1, ["b"])
    scope.return_value = (False, ["b"])
    assert await fetch(limit=1) == (1, ["b"])
    scope.return_value = (False, [])
    assert await fetch(limit=1) == (0, [])


@pytest.mark.parametrize("query", ["limit=0", "limit=101", "offset=-1"])
async def test_invalid_page(client, query):
    assert (await client.get(f"/modules?{query}")).status_code == 422
