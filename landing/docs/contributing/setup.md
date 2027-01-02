---
title: "Development Setup & Monorepo Environment"
description: "Setting up your local environment for contributing to The Last Deploy v2."
section: "Contributing"
---

## Prerequisites

What you need depends on the part of the monorepo you are working on:

* **Full local web stack (recommended):** Docker (24+), Docker Compose, and Make
* **Go CLI (`agent/`):** Go 1.25+
* **Web Frontend (`web/frontend/`) & Landing (`landing/`):** Node.js 18+ and npm
* **Backend API (`web/backend/`):** Python 3.11+

## Local Microservice Stack

Fork the repository on GitHub, clone your fork, and boot the complete isolated local stack:

```bash
git clone https://github.com/<your-username>/thelastdeploy.git
cd thelastdeploy

make dev-up
```

This starts 5 containers via Docker Compose:

* **Frontend Dashboard (`tld-frontend`):** `http://localhost:9000` (`http://<slug>.org.localhost:9000` for organization workspaces)
* **Backend API & Swagger Docs (`tld-backend`):** `http://localhost:9001` (`http://localhost:9001/docs`)
* **Landing Page & Docs (`tld-landing`):** `http://localhost:9002`
* **Local Mail Catcher (`tld-mailpit`):** `http://localhost:9003` (catches all local signup verification, password-reset, and invitation emails so no real SMTP credentials are needed)
* **PostgreSQL Database (`tld-db`):** `localhost:5432`

Common `Makefile` workflow targets:

* `make dev-up` / `make dev-down` / `make dev-logs` — start, stop, or tail the local Docker Compose stack
* `make dev-migrate` — run Alembic database migrations inside the local stack
* `make dev-clean` — stop containers and wipe local database volumes for a fresh start
* `make verify` — run `gofmt` check, `go vet ./...`, and `go test ./...` for the Go CLI

## Compiling the Dev CLI Agent

When developing locally, use the **dev build** so the CLI targets your local backend (`http://localhost:9001`) and stores state in an isolated `~/.tld-dev` directory instead of touching your production `~/.tld` configuration:

```bash
make build-dev
./bin/tld-dev doctor
./bin/tld-dev version
```

For production builds, use `make build` (`./bin/tld`) or `make install` (`/usr/local/bin/tld`).

## Authoring Curriculum & Architecture Guides

* **Curriculum Authoring (v2):** Modules and labs are stored in PostgreSQL and authored either through the web **Curriculum Builder** or locally with `tld pull <module-id>` and `tld publish <dir>` (requires `content.publish` permission in the active workspace) using `module.json`, `content.md`, `lab.json`, `README.md`, and `validator.sh`.
* **Architecture & Testing Standards:** Before editing code, read `AGENTS.md` at the repository root—it routes you to the exact architecture guides for each area:
  * Backend API (`web/backend/`): `.agents/skills/backend-architecture/SKILL.md`
  * Web Frontend & Landing (`web/frontend/`, `landing/`): `.agents/skills/frontend-architecture/SKILL.md`
  * Go CLI & TUI (`agent/`): `.agents/skills/cli-architecture/SKILL.md`
  * Platform Test Suites (`tests/`): `.agents/skills/testing-standards/SKILL.md`

See [Good First Issues](/docs/contributing/good-first-issues) and [Pull Request Guidelines](/docs/contributing/pull-requests) for the next steps.
