# AGENTS.md — AI Contributor & Agent Routing Guide

Welcome to **The Last Deploy (TLD)**.
If you are an AI coding assistant working on this repository, **read this file first** and follow the routing table below before editing any code.

---

## 1. Non-Negotiable Repository Standards

1. **Learner-First Terminology:** Always refer to people using TLD to learn as **learners** (never "users") in UI copy, CLI output, documentation, and issue/PR descriptions.
2. **No Unsolicited Major Features:** Current focus is on **refining and optimizing** existing features, improving **learner experience (UX)**, strengthening **documentation**, **security hardening**, and building **platform test suites** under `tests/`.
3. **No Low-Effort or Spam PRs:** Every change must solve a real problem cleanly, match existing architecture, and include verified test/build output. Never submit trivial 1-line formatting or comment-only PRs.
4. **Never Claim Unverified Checks:** Only report tests, builds, or typechecks as passing if you actually ran them after your final edit.

---

## 2. Task Routing ("To do X, read Y")

| Area / Task | Files | Read Before Editing |
|---|---|---|
| **Backend API** (`FastAPI`, `SQLAlchemy`, `Alembic`, `RBAC`, `Settings`) | `web/backend/` | [`.agents/skills/backend-architecture/SKILL.md`](./.agents/skills/backend-architecture/SKILL.md) |
| **Web Frontend & Landing** (`Next.js`, `Tailwind`, `Matrix UI`, `Docs`) | `web/frontend/`, `landing/` | [`.agents/skills/frontend-architecture/SKILL.md`](./.agents/skills/frontend-architecture/SKILL.md) |
| **CLI & Bubble Tea TUI** (`Go`, `agent/cmd/`, `agent/internal/`) | `agent/` | [`.agents/skills/cli-architecture/SKILL.md`](./.agents/skills/cli-architecture/SKILL.md) |
| **Platform Test Suites & Runners** (`backend`, `frontend`, `landing`, `cli`) | `tests/` | [`.agents/skills/testing-standards/SKILL.md`](./.agents/skills/testing-standards/SKILL.md) |
| **Lab Scenario Auditing & Lab Tests** | `tests/labs/` | [`.agents/skills/lab-testing-guide/SKILL.md`](./.agents/skills/lab-testing-guide/SKILL.md) and [`.agents/rules/lab-testing.md`](./.agents/rules/lab-testing.md) |
| **Curriculum / Module Authoring** | `modules/` | [`.agents/rules/modules-create.md`](./.agents/rules/modules-create.md) |

---

## 3. Verification Commands by Component

- **Go CLI (`agent/`):**
  ```bash
  make verify        # runs gofmt check, go vet ./..., and go test ./...
  make build-dev     # builds ./bin/tld-dev pointing to localhost:9001
  ```
- **Web Frontend (`web/frontend/`):**
  ```bash
  cd web/frontend && npx tsc --noEmit && npm run lint
  # Or inside Docker: docker exec tld-frontend ./node_modules/.bin/tsc --noEmit
  ```
- **Landing & Docs (`landing/`):**
  ```bash
  cd landing && npx tsc --noEmit && npm run build
  ```
- **Backend (`web/backend/`):**
  ```bash
  docker restart tld-backend
  # Verify OpenAPI / health: curl -sf http://localhost:9001/health
  ```
- **Lab Tests (`tests/labs/`):**
  *Do not execute lab test suites unless explicitly requested by a maintainer.*
  ```bash
  make test-lab ID=<lab-id>
  ```

