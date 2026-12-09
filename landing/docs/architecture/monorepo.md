---
title: "Monorepo Structure & Build Tools"
description: "Repository organization, Makefile targets, and Docker Compose development environment."
section: "Architecture"
---

The Last Deploy is structured as a monorepo containing all platform services, CLI tools, and development infrastructure.

## Directory Organization

```text
thelastdeploy/
├── agent/                             # Go CLI source code (main.go, cmd/, internal/)
│   ├── cmd/                           # Thin Cobra command wrappers
│   └── internal/                      # tui, api, builder, cache, sync, runtime, validator, doctor, status, updater
├── infra/local/                       # Docker Compose & local dev configuration
├── landing/                           # Landing page & docs app (docs.thelastdeploy.com)
│   ├── docs/                          # Markdown documentation content (.md)
│   └── lib/docs/navigation.ts         # Documentation navigation tree
├── web/                               # Platform web services
│   ├── backend/                       # Python FastAPI REST API (routers, services, models, schemas, settings, onboarding)
│   └── frontend/                      # Next.js multi-tenant dashboard (lib/api, lib/types, components/org, components/platform)
└── Makefile                           # Project build and orchestration targets
```

## Makefile Targets

The root `Makefile` orchestrates building binaries, running test suites, and launching local development environments.

| Target | Command | Purpose |
| :--- | :--- | :--- |
| `make build` | `go build -o bin/tld ./agent` | Compiles the Go CLI binary for host architecture into `bin/tld`. |
| `make install` | `cp bin/tld /usr/local/bin/tld` | Copies compiled binary to system path. |
| `make dev-up` | `docker compose -f infra/local/docker-compose.yml up --build -d` | Launches local database, backend, frontend, landing, and mailpit containers. |
| `make dev-down` | `docker compose -f infra/local/docker-compose.yml down` | Stops and removes local development containers. |
| `make verify` | `go fmt + go vet + go test` | Runs Go formatting checks, static analysis (`go vet`), and unit test suites. |
| `make dist` | Cross-compilation scripts | Builds static release binaries for Linux (`amd64`/`arm64`) and macOS (`amd64`/`arm64`) in `dist/`. |

## Local Stack Services (`infra/local/docker-compose.yml`)

Running `make dev-up` boots five microservices connected over bridge network `tld-net`:

1. **`db` (Port 5432):** PostgreSQL 16 Alpine container storing organizations, users, curriculum, XP, streaks, and progress.
2. **`backend` (Port 9001):** FastAPI server exposing API routes for auth, multi-tenant orgs, curriculum bundles, and signed completions.
3. **`frontend` (Port 9000):** Next.js multi-tenant dashboard app (`localhost:9000` and `<slug>.org.localhost:9000`).
4. **`landing` (Port 9002):** Next.js application serving `docs.thelastdeploy.com`.
5. **`mailpit` (Ports 9003 / 1025):** Local catch-all SMTP server (`1025`) and Web Inbox UI (`http://localhost:9003`) for testing onboarding, verification, and password-reset emails in development.
