---
title: "System Architecture Overview"
description: "High-level architecture, component topology, and data flow of The Last Deploy platform."
section: "Architecture"
---

The Last Deploy (TLD) is built around a local-first execution model. Lab environments are not provisioned in the cloud: a compiled Go CLI (`tld`) runs them as Docker containers on the learner's own machine. A hosted API stores workspaces, curriculum, and progress.

## System Topology

```mermaid
graph TB
    subgraph LM["LEARNER MACHINE"]
        CLI["<b>tld CLI</b><br/>Go + Bubble Tea TUI"]
        CACHE["<b>Workspace Cache</b><br/>~/.tld/workspaces/&lt;org-slug&gt;/"]
        LAB["<b>Lab Container</b><br/>tld-lab-&lt;lab-id&gt;"]

        CLI --> CACHE
        CLI -->|docker run / exec / cp| LAB
    end

    subgraph INFRA["TLD SERVICES"]
        DASH["<b>Web Dashboard</b><br/>Next.js"]
        API["<b>Backend API</b><br/>FastAPI"]
        DB[("<b>PostgreSQL 16</b><br/>Workspaces, curriculum, progress")]
        DOCS["<b>Docs & Landing</b><br/>Next.js"]

        DASH --> API
        API --> DB
    end

    REG["<b>Container Registry</b><br/>ghcr.io/thelastdeploy"]

    CLI -->|Device auth, bundle sync, signed results| API
    REG -->|Lab images| LAB
```

## Multi-Tenant Workspaces

Every organization has its own workspace with its own members, roles, settings, curriculum, learning paths, and cohorts. One organization of type `platform` (slug `tld`) is the default workspace.

The web dashboard selects a workspace from the subdomain (`<slug>.org.thelastdeploy.com`). The CLI selects it with `tld workspace switch <slug>` and sends it to the API in the `X-Organization-Slug` header.

## Subsystem Breakdown

### 1. CLI (`agent/`)
Release builds target Linux and macOS (`amd64`/`arm64`). The CLI provides direct subcommands and an interactive TUI, keeps a separate curriculum cache per workspace, runs lab containers, executes validators, and submits HMAC-signed results.

### 2. Backend API (`web/backend/`)
FastAPI service backed by PostgreSQL through SQLAlchemy 2.0 (async), `asyncpg`, and Alembic. It handles authentication, CLI device authorization, workspaces and RBAC, curriculum publishing, bundle downloads (`GET /cli/sync/bundle`), and result verification (`POST /results`).

### 3. Web Dashboard (`web/frontend/`)
Next.js App Router application (port 9000 locally). Provides curriculum browsing and reading, learning paths, cohorts, workspace management, and platform administration.

### 4. Docs & Landing (`landing/`)
Next.js application (port 9002 locally) that renders the Markdown files in `landing/docs/`, with navigation defined in `landing/lib/docs/navigation.ts`.

## Curriculum Storage

PostgreSQL is what the API and CLI read curriculum from. Modules, sections, lab definitions, and validator scripts are database rows, published with `tld publish` through the builder API. When a GitHub token is configured, the backend also pushes challenge files to a repository as a background task.

## Execution Trace: Starting and Checking a Lab

1. **Sync:** `tld sync --all` downloads the `.tar.gz` bundle for the active workspace, using an ETag to skip unchanged content.
2. **Start:** `tld start <lab-id>` creates the lab container, applies the lab's seed commands, and opens a shell in it.
3. **Debug:** The learner investigates and fixes the problem inside that shell.
4. **Check:** `tld check` runs the validator. On a pass, the CLI signs the result with the device key and posts it to `POST /results` to credit XP.