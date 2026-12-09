---
title: "System Architecture Overview"
description: "High-level architecture, component topology, and data flow of The Last Deploy platform."
section: "Architecture"
---

The Last Deploy (TLD) is built around a local-first execution model. Instead of provisioning multi-tenant cloud instances on AWS or GCP, TLD provisions isolated container environments on your local machine using Docker and a compiled Go CLI agent (`tld`).

## System Topology

```mermaid
graph TB
    subgraph UM["USER MACHINE (Local Hardware)"]
        direction LR
        CLI["<b>tld CLI Agent</b><br/><code>Go Binary + Bubble Tea TUI</code>"]
        LAB["<b>Local Lab Environment</b><br/><code>Docker Containers</code>"]
        TERM["<b>Shell / Terminal</b><br/><code>Investigate & Fix</code>"]

        CLI -->|Docker CLI / Runtime| LAB
        LAB -->|User Shell| TERM
    end

    subgraph INFRA["TLD INFRASTRUCTURE (Cloud / Server)"]
        direction LR
        API["<b>FastAPI Backend</b><br/><code>Port 9001</code>"]
        DB[("<b>PostgreSQL 16 Database</b><br/><code>Orgs, Curriculum, Progress, XP</code>")]
        REG["<b>Docker Registry</b><br/><code>Lab Images</code>"]
        DASH["<b>Next.js Dashboard</b><br/><code>Port 9000 / *.org</code>"]
        DOCS["<b>Next.js Docs & Landing</b><br/><code>Port 9002</code>"]

        DASH --> API
        API --> DB
        DOCS --> API
    end

    CLI -->|Device Auth / Bundle Sync / Signed Results| API
    REG -->|Pull Images| LAB
```

## Subsystem Breakdown

### 1. CLI Agent (`agent/`)
Compiled Go application (`tld`) targeting Linux and macOS (`amd64`/`arm64`). It includes an interactive Bubble Tea TUI (`tld`) alongside direct subcommands, manages isolated per-workspace `.tar.gz` curriculum bundles (`~/.tld/workspaces/<org-slug>/challenges/`), orchestrates Docker lab containers, executes `validator.sh`, and submits HMAC-signed completion results to the backend API.

### 2. Backend REST API (`web/backend/`)
Python 3.12 FastAPI service backed by PostgreSQL 16 (via AsyncPG, SQLAlchemy 2.0, and Alembic). Organized into layered `routers/` and `services/`, it handles JWT auth, CLI Device Code pairing, multi-tenant organizations, RBAC, curriculum authoring, `.tar.gz` bundle streaming (`GET /cli/sync/bundle`), and HMAC-verified result submission (`POST /results`).

### 3. Multi-Tenant Learning Dashboard (`web/frontend/`)
Next.js App Router application listening on port 9000. Serves the default platform workspace at `app.thelastdeploy.com` (`localhost:9000` locally) and organization workspaces at `<slug>.org.thelastdeploy.com` (`<slug>.org.localhost:9000` locally). Provides curriculum browsing, section reading tracking, cohorts, RBAC administration, and the web Curriculum Builder.

### 4. Documentation Site (`landing/`)
Next.js application serving `docs.thelastdeploy.com` on port 9002. Renders Markdown files from `landing/docs/` with navigation configured in `landing/lib/docs/navigation.ts`.

## Execution Trace: Starting and Checking a Lab

1. **Workspace Sync:** Running `tld sync --all` (or `[s] Sync Curriculum` in `tld`) downloads the `.tar.gz` curriculum bundle for your `active_org` from `GET /cli/sync/bundle` with ETag caching.
2. **Environment Setup:** Running `tld start <lab-id>` (or selecting the lab in `tld`) provisions an isolated Docker container for the lab, attaches `active_org` context, and opens an interactive shell.
3. **Local Debugging:** You investigate and resolve the issue inside the container shell using standard Linux/DevOps tools (`docker`, `curl`, `ss`, `systemctl`, editors).
4. **Signed Validation:** Running `tld check` executes `validator.sh` inside the container. If all assertions pass (`[ok] PASSED`), the CLI signs the result with `~/.tld/device.key` (HMAC) and posts it to `POST /results` to credit XP in your active workspace.
