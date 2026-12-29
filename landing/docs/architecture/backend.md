---
title: "Backend Architecture & REST API"
description: "FastAPI routers and services, RBAC, HMAC result verification, rate limiting, and bundle sync."
section: "Architecture"
---

The TLD backend (`web/backend/`) is an asynchronous REST API. `main.py` creates the FastAPI app and registers the routers found under `app/`.

## Technology Stack

* **API:** FastAPI on Uvicorn
* **ORM and database:** SQLAlchemy 2.0 (async), `asyncpg`, PostgreSQL 16
* **Migrations:** Alembic
* **Schemas:** Pydantic v2
* **Password hashing:** Passlib with bcrypt
* **Tokens:** JWT (HS256) via `python-jose`, each tied to a revocable server-side session

## Package Layout (`web/backend/app/`)

* `routers/`: HTTP handlers: `auth`, `users`, `modules`, `results`, `builder`, `analytics`, `onboarding`, `invitations`, `settings`, `platform`, and the organization routers in `routers/org/` (`overview`, `members`, `roles`, `cohorts`, `learning_paths`, `curriculum`, `audit`).
* `services/`: Domain logic (`auth/`, `curriculum/`, `email/`, `org/`, `audit.py`, `xp.py`).
* `models/` and `schemas/`: SQLAlchemy models and Pydantic schemas.
* `core/`: Authentication dependencies, RBAC checks, database session, rate limiting.
* `settings/`: Registry and service for organization settings.
* `onboarding/`: Invitation and onboarding logic.
* `analytics/`: Reporting and CSV export helpers.

## Workspaces and RBAC

The workspace for a request comes from an organization header (`X-Organization-Id` or `X-Organization-Slug`), the `{org_slug}` path parameter, or the subdomain. Without one, the default depends on the endpoint, so clients should always state the workspace.

Each membership has one role, and each role carries permission keys such as `content.publish` or `cohorts.manage`. New organizations are seeded with `owner`, `admin`, `instructor`, and `learner` roles. Platform permissions are granted separately. Platform administrators can act across organizations.

Organization settings affect what learners see. For example, `content.learner_scope = enrolled_cohorts` limits learners without content management permissions to modules in their active cohorts' learning paths.

## Result Verification (`POST /results`)

* A passing submission requires authentication and an HMAC-SHA256 signature made with the session's device key, which is issued at `tld login`.
* The signed payload is `lab_id:section_id:passed:output:validator_hash:timestamp`.
* If the lab has a stored validator hash, the submitted hash must match it. Otherwise the learner is asked to run `tld sync`.
* Failed checks award no XP and are not stored.
* XP is recorded per organization membership, for each of the learner's memberships that uses the lab.

## Rate Limiting

A sliding-window limit per client IP protects registration, login, email verification, verification resend, password reset, and CLI authorization and token polling. The counters are held in memory, so each backend process counts separately. `POST /results` is not rate limited.

## Curriculum Bundle Sync (`GET /cli/sync/bundle`)

The CLI downloads curriculum as a `.tar.gz` archive built from PostgreSQL, optionally filtered by `module` or `lab`:

```text
<module-id>/module.json
<module-id>/sections/<section-id>/section.json
<module-id>/sections/<section-id>/content.md
<module-id>/sections/<section-id>/labs/<lab-id>/lab.json
<module-id>/sections/<section-id>/labs/<lab-id>/validator.sh
```

The bundle contains only what the caller may see in the workspace. The response has an `ETag` derived from the content versions, hashes, and timestamps; a matching `If-None-Match` returns `304 Not Modified`.

## CLI Device Authorization

```text
1. CLI      ── POST /cli/device-code ──>  API
            <── device_code, user_code, verification_uri ──

2. Browser  ── opens /cli/verify?code=... on the dashboard
            ── POST /cli/authorize (signed in) ──>  API

3. CLI      ── polls POST /cli/token ──>  API
            <── access_token, token_type, device_key ──
```

Device codes expire after 5 minutes. The CLI polls every 3 seconds.

## Email

Email is sent through `services/email/`: Resend in production, SMTP (Mailpit) in local development, and console logging as a fallback.