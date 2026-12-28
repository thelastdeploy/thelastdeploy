import pytest


async def test_manager_sees_own_cohort(client, members):
    response = await client.get(
        "/organizations/north/cohorts", headers=members["manager"]
    )
    assert response.status_code == 200
    assert [cohort["name"] for cohort in response.json()] == ["north"]


@pytest.mark.parametrize("role", ["manager", "learner"])
async def test_other_organization_is_private(client, members, role):
    response = await client.get("/organizations/south/cohorts", headers=members[role])
    assert response.status_code == 403


async def test_private_cohorts_require_sign_in(client, organizations):
    response = await client.get("/organizations/north/cohorts")
    assert response.status_code == 401
