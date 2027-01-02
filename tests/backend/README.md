# Backend tests

From the repository root, start Docker and activate a Python 3.12 virtual environment.

```sh
python -m pip install -r tests/backend/requirements.txt
tests/backend/run.sh -q
tests/backend/run.sh -k cohort
```

The runner starts PostgreSQL 16 on a random loopback port. It sets test configuration before importing the backend and applies the real Alembic migrations. No running API or development database is needed. The exit trap removes the container even when a test fails.

Open `tests/backend/reports/index.html` for the latest report. The runner forwards arguments to pytest.

## Adding a test

Use `client` to call FastAPI in process and `db` to seed rows. Both share a session inside a transaction that rolls back after each test, including when a handler calls commit. Use the injected session for writes so they stay inside that transaction.

The `organizations` fixture creates north and south with one cohort each. The `members` fixture returns authorization headers for a manager with the admin role and a learner, both in north. See `test_cohorts.py` for examples. The original rate limit, configuration and API checks now run here too.
