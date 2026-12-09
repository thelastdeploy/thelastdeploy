---
title: "Backend Architecture & REST API"
description: "FastAPI layered routers/services, HMAC result verification, rate limiting, and bundle sync."
section: "Architecture"
---

The TLD Backend (`web/backend/`) is an asynchronous REST API built with FastAPI, Async SQLAlchemy 2.0, AsyncPG, Alembic, and PostgreSQL 16. It follows a layered architecture separating HTTP routers from business-logic services.

## Technology Stack

* **API Framework:** FastAPI (Uvicorn ASGI runner)
* **ORM & Database:** SQLAlchemy 2.0 (Async) + `asyncpg` driver + PostgreSQL 16 / Neon
* **Migrations:** Alembic
* **Data Schemas:** Pydantic v2
* **Password Hashing:** Passlib with bcrypt
* **Token Management:** PyJWT (HS256)

## Layered Package Structure (`web/backend/app/`)

* `routers/`: Thin HTTP route handlers (`auth`, `cli`, `modules`, `builder`, `results`, `organizations`, `cohorts`, `paths`, `users`, `platform`, `analytics`).
* `services/`: Domain and database business logic isolated from FastAPI request/response glue.
* `models/` & `schemas/`: SQLAlchemy ORM definitions and Pydantic v2 request/response models.
* `settings/` & `onboarding/`: Organization settings, RBAC role management, and invitation/onboarding flows.
* `analytics/` & `core/`: Reporting helpers, security utilities, HMAC verification, and rate-limiting middleware.

## Security, Signatures & Rate Limiting

* **Mandatory HMAC Result Verification (`POST /results`):** Lab completion submissions from `tld check` must include a valid HMAC-SHA256 signature generated with the user's paired `device.key`. Unsigned or tampered payloads are rejected.
* **Rate Limiting:** Auth, CLI device polling, and result submission endpoints enforce per-IP / per-user rate limits to prevent abuse.
* **Multi-Tenant Scoping:** Organization-scoped routes resolve the active tenant from the request context and enforce membership + RBAC permissions (`content.publish`, `org.manage`, etc.).

## Curriculum Bundle Sync (`GET /cli/sync/bundle`)

Rather than fetching raw files from GitHub, the CLI syncs directly from PostgreSQL:

1. The backend streams a compressed `.tar.gz` archive containing all modules, sections, labs, `README.md`, and `validator.sh` scripts visible in the caller's active workspace.
2. Responses include an `ETag` computed from workspace content timestamps; unchanged workspaces receive `304 Not Modified`.

## CLI Device Authorization Sequence

To authenticate a terminal without typing passwords into shell prompts, `tld login` implements a device code flow:

```text
1. CLI Agent ────────> POST /cli/device-code ────────> Backend API
                       <────── device_code, user_code ────────

2. User Browser ──────> GET /cli/verify?code=... ─────> POST /cli/authorize

3. CLI Agent ────────> Polls POST /cli/token ─────────> Receives JWT, device_key, active_org
```
