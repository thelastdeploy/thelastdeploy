---
title: "Monorepo Structure & Build Tools"
description: "Repository organization, Makefile targets, test layout, and Docker Compose development environment."
section: "Architecture"
---

The Last Deploy is a monorepo containing the platform services, CLI, lab images, tests, and local development infrastructure.

## Directory Organization

```text
thelastdeploy/
├── agent/              # Go CLI (main.go, cmd/, internal/)
├── web/
│   ├── backend/        # FastAPI app (main.py, app/, alembic/)
│   └── frontend/       # Next.js dashboard (app/, components/, lib/, hooks/)
├── landing/            # Landing page and docs app
│   ├── docs/           # Markdown documentation
│   └── lib/docs/       # Docs loader and navigation.ts
├── infra/
│   ├── images/         # Lab environment images
│   └── local/          # Docker Compose stack and Dockerfiles
├── tests/              # Platform and curriculum test suites
├── .agents/            # Skills and rules for AI contributors
├── AGENTS.md           # Contributor and agent routing guide
└── Makefile            # Build, verification, and dev stack targets
```

## Test Layout

| Directory | Scope | Current state |
| :--- | :--- | :--- |
| `tests/labs/` | Lab scenario runner (`run.sh`) and learner journeys by track (`docker`, `git`, `k8s`, `linux`, `nginx`, `terraform`) | Active |
| `tests/backend/` | Backend unit and integration tests | Reserved (README only) |
| `tests/frontend/` | Dashboard component and end-to-end tests | Reserved (README only) |
| `tests/landing/` | Docs and landing checks | Reserved (README only) |
| `tests/cli/` | CLI and TUI integration tests | Reserved (README only) |

Go unit tests live beside the source as `agent/**/*_test.go`. The backend also has a test file at `web/backend/tests/`.

## Makefile Targets

| Target | Purpose |
| :--- | :--- |
| `make build` | Builds the production CLI to `bin/tld`. |
| `make build-dev` | Builds `bin/tld-dev`, pointed at `localhost:9001` with its config in `~/.tld-dev`. |
| `make install` / `make install-dev` | Builds and copies the binary to `/usr/local/bin`. |
| `make verify` | Checks `gofmt`, then runs `go vet` and `go test`. |
| `make dist` | Runs `verify`, then cross-compiles Linux and macOS (`amd64`/`arm64`) binaries with checksums into `dist/`. |
| `make test-labs` | Runs the whole lab suite. It provisions Docker containers. |
| `make test-lab ID=<lab-id>` | Runs the tests for one lab. |
| `make images` | Builds the lab environment images locally. |
| `make dev-up` | Builds and starts the local stack. |
| `make dev-migrate` | Runs `alembic upgrade head` in the backend container. |
| `make dev-logs` | Follows the stack logs. |
| `make dev-down` | Stops and removes the containers. |
| `make dev-clean` | Same as `dev-down`, and also **deletes the database volume**. |

## Local Stack (`infra/local/docker-compose.yml`)

The Compose project `tld-local` runs five services on the `tld-net` bridge network:

| Service | Host port | Role |
| :--- | :--- | :--- |
| `db` | 5432 | PostgreSQL 16 (Alpine), data in the `tld_db_data` volume |
| `backend` | 9001 | FastAPI API |
| `frontend` | 9000 | Dashboard dev server (`localhost:9000`, `<slug>.org.localhost:9000`) |
| `landing` | 9002 | Docs and landing dev server |
| `mailpit` | 9003 (inbox), 1025 (SMTP) | Catches development email |

Migrations do not run automatically when the stack starts, so run `make dev-migrate` after `make dev-up` on a new database.

The `web/backend` and `web/frontend` directories are mounted into their containers. The backend runs without auto-reload, so use `docker restart tld-backend` after changing it. `landing` is not mounted; rebuild it to see changes.