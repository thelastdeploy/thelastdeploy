---
title: "Changelog & Release Notes"
description: "History of changes across TLD CLI, API services, and documentation."
section: "Community"
---

## Release History

### v2.0.0 — Interactive TUI, Multi-Org Workspaces & Bundle Sync

#### CLI (`tld`)
* **Interactive Terminal UI (`tld` / `tld tui`):** Running `tld` with no arguments launches a full-screen interactive TUI to browse tracks, modules, sections, and labs, search with `/`, inspect active labs, switch workspaces, sync curriculum, run `doctor`, or log in/out.
* **Multi-Organization Workspaces (`tld workspace`):** Added `tld workspace` and `tld workspace switch <slug>` with isolated per-workspace storage under `~/.tld/workspaces/<org-slug>/challenges/`.
* **PostgreSQL Bundle Sync (`tld sync`):** Replaced GitHub raw file fetching with authenticated `.tar.gz` bundle downloads (`GET /cli/sync/bundle`) and ETag caching.
* **Authoring Commands (`tld publish`, `tld pull`):** Added `tld publish <dir>` to publish custom modules to a workspace and `tld pull <module-id>` to export modules locally for editing (gated by `content.publish` permissions; `pull` hidden in `platform` orgs).
* **Compact Status & List (`tld status`, `tld list`):** Updated `tld status` to a compact summary and moved track/module/lab hierarchy listing to `tld list [track|module]`.
* **YAML Config & Cleaner ASCII Output:** Migrated CLI config to `~/.tld/config.yaml` and standardized CLI/TUI status indicators to clean ASCII (`[ok]`, `[warn]`, `[fail]`).

### v1.1.0 — Docs Architecture & System Diagnostics

#### CLI (`tld`)
* Added `tld doctor` command to check Docker socket accessibility, user group permissions, and disk space.
* Refactored device auth polling loop in `tld login` to handle authorization timeouts cleanly.
* Updated `tld check` to output detailed execution logs when validation scripts fail with exit code `1`.

#### Documentation
* Migrated documentation architecture to decoupled Markdown files stored in `landing/docs/`.
* Added file-based slug routing and YAML navigation configuration in `landing/navigation.yaml`.

#### Labs
* Introduced advanced Docker networking labs covering bridge network inspection and custom DNS resolution.
* Fixed container cleanup behavior in `tld lab stop` to prevent dangling volume resource leaks.

---

### v1.0.0 — Initial Open Source Release

#### Core System
* Initial release of TLD monorepo containing Go CLI, FastAPI backend, PostgreSQL schema, and Next.js user dashboard.
* Local lab environment runner utilizing Docker Unix socket communication.
* Initial Linux, Docker, and Web Architecture lab tracks.