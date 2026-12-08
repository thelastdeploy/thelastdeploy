---
name: backend-architecture
description: >-
  Backend architecture, code organization, RBAC, settings, and email delivery standards
  for The Last Deploy FastAPI backend (web/backend). Read before making backend changes.
---

# The Last Deploy — Backend Architecture & Standards

Use this skill whenever adding or modifying code in `web/backend/`.

---

## 1. Directory & Layering Structure

`web/backend/app/` follows a strict layered architecture:

- `app/routers/`: Thin HTTP controllers (request parsing, dependency-injected RBAC, calling services, returning Pydantic schemas). Never put heavy business logic or multi-step queries directly in routers if a service exists.
  - `app/routers/org/`: Organization-scoped routers (`overview.py`, `members.py`, `roles.py`, `cohorts.py`, `learning_paths.py`, `curriculum.py`, `analytics.py`, `settings.py`).
  - Top-level routers: `auth.py`, `users.py`, `invitations.py`, `onboarding.py`, `modules.py`, `platform.py`, `cli.py`, `health.py`.
- `app/services/`: Domain business logic organized by domain subpackages:
  - `app/services/auth/`: Authentication & token helpers.
  - `app/services/curriculum/`: Catalog resolution, module/section queries, progress tracking (`catalog.py`, `helpers.py`).
  - `app/services/email/`: Modular email delivery (`transports.py`, `templates.py`, `service.py`, `__init__.py`).
  - `app/services/org/`: Organization role seeding & membership helpers (`roles.py`).
  - Shared single-file services: `audit.py` (`log_audit_event`), `xp.py`.
- `app/models/`: SQLAlchemy 2.0 async ORM models (`__init__.py` re-exports all models).
- `app/schemas/`: Pydantic v2 request/response schemas (`__init__.py` re-exports all schemas).
- `app/core/`: Auth dependencies, RBAC permission checks (`require_permission`, `require_any_permission`, `require_platform_permission`, `has_org_permission`, `has_platform_permission`, `is_user_platform_admin`), database session (`get_db`), security utilities.
- `app/settings/`: Code-defined organization settings registry (`registry.py`) and service (`service.py`).
- `app/onboarding/`: Onboarding & invitation token/acceptance domain logic (`service.py`).

---

## 2. RBAC & Visibility Rules

1. **Always enforce RBAC on endpoints** using dependencies from `app.core`:
   - Org endpoints: `require_permission("...")` or `require_any_permission(...)`.
   - Platform endpoints: `require_platform_permission("...")`.
2. **Workspace Managers vs. Learners**:
   - Learner-facing visibility/scope settings (`content.learner_scope`, `cohorts.learner_visibility`) apply to regular learners **only**.
   - Users with workspace management permissions for that domain (or platform admins) must bypass learner scope restrictions:
     - **Cohorts**: `cohorts.view`, `cohorts.manage`, `cohorts.members.manage`
     - **Learning Paths**: `learning_paths.view`, `learning_paths.manage`
     - **Modules / Content**: `content.view`, `content.publish`, `content.verify`, `content.status.manage`
   - In `content.learner_scope == "enrolled_cohorts"`, non-managers are strictly scoped to modules and learning paths inside active cohorts they are actively enrolled in (even if a learning path's `visibility` is `"public"`).

---

## 3. Organization Settings (`app/settings/`)

- All org settings must be registered in `app/settings/registry.py` (`_SETTINGS_REGISTRY`) and added to `TIER_DEFAULT_SETTINGS` (`free`, `starter`, `enterprise`) if enabled by default.
- Enforce invariants in `SettingsService.update_setting_by_org_admin` and `update_setting_by_platform_admin` (for example, `cohorts.max_active_cohorts` cannot be lowered below the current active cohort count, and `security.verified_domains` mirrors onto `Organization.domains`).

---

## 4. Email Delivery (`app/services/email/`)

- Never send emails directly from routers using `httpx` or `smtplib`. Always schedule via `app.services.email`:
  - `send_verification_email`, `send_reset_password_email`, `send_invitation_email`.
- Transport routing in `deliver_email`:
  1. **Production** (`ENVIRONMENT != "development"` and `RESEND_API_KEY` set) → Resend API.
  2. **Development** (`SMTP_HOST` set, e.g. `mailpit:1025` with Web UI at `http://localhost:9003`) → SMTP to Mailpit. Do **not** dump raw HTML to stdout by default.
  3. **Fallback** → `log_email_to_console` only if the primary transport fails or no transport is configured.

---

## 5. Audit Logging & Verification

- State-mutating org/platform/cohort/invitation actions should call `await log_audit_event(...)`.
- After backend edits, restart and verify inside Docker:
  - `docker restart tld-backend`
  - Verify `http://localhost:9001/openapi.json` returns `200` and run targeted `python3 -c "..."` checks inside `tld-backend`.

