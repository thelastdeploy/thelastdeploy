---
title: "Development Setup & Monorepo Environment"
description: "Setting up your local environment for contributing to TLD."
section: "Contributing"
---

## Prerequisites

To build and run the TLD monorepo locally, you need:
* **Go 1.22+**
* **Node.js 20+ & npm**
* **Python 3.12+**
* **Docker Engine & Docker Compose**
* **Make**

## Local Microservice Stack

Boot the complete local development environment:

```bash
git clone https://github.com/thelastdeploy/thelastdeploy.git
cd thelastdeploy

make dev-up
```

This starts 5 containers via Docker Compose:
* **Backend API (`tld-backend`):** `http://localhost:9001`
* **Frontend UI (`tld-frontend`):** `http://localhost:9000` (`http://<slug>.org.localhost:9000` for organization workspaces)
* **Landing Page & Docs (`tld-landing`):** `http://localhost:9002`
* **Local Mail Catcher (`tld-mailpit`):** `http://localhost:9003` (SMTP on `1025`; catches all dev verification, password-reset, and invitation emails)
* **PostgreSQL Database (`tld-db`):** `localhost:5432`

Common `Makefile` workflow targets:
* `make dev-up` / `make dev-down` / `make dev-logs` — start, stop, or tail the local Docker Compose stack
* `make build` / `make install` — compile `./bin/tld` or install to `/usr/local/bin/tld`

## Compiling the CLI Agent

Build the Go CLI binary locally:

```bash
make build
./bin/tld version
```

## Authoring Curriculum & Conventions

* **Curriculum Authoring:** Modules and labs live in PostgreSQL. Authors with `content.publish` permission can export a module via `tld pull <module-id>`, edit `module.json`, `content.md`, `lab.json`, and `validator.sh` locally, and publish changes back with `tld publish <dir>` (or use the web Curriculum Builder).
* **Architecture Standards:** Backend changes follow `.agents/skills/backend-architecture/SKILL.md` (layered routers, services, RBAC) and frontend changes follow `.agents/skills/frontend-architecture/SKILL.md` (centralized `lib/api` & `lib/types`, RBAC gating, architectural matrix UI).
