---
title: "Coding Standards"
description: "Repository conventions and language standards for Go, Python, TypeScript, Shell scripts, and tests."
section: "Contributing"
---

## Repository-Wide Standards

* **Learner-first terminology:** Always refer to people learning on TLD as **learners** (never "users") across UI copy, CLI output, documentation, and PR descriptions.
* **Architecture routing:** Before modifying code, check `AGENTS.md` and the relevant `.agents/skills/*/SKILL.md` guide for your component.
* **RBAC over hardcoded roles:** Gate protected actions using permission checks (`hasOrgPerm` / `hasPlatformPerm` on the frontend and permission dependencies on the backend) rather than hardcoded role names.

## Standards by Language

### 1. Go (`agent/`)
* Format code with `gofmt` and run static analysis with `go vet ./...`.
* Run `make verify` (`gofmt`, `go vet ./...`, and `go test ./...`) before committing.
* Keep CLI command wiring in `agent/cmd/` and reusable packages in `agent/internal/`.

### 2. Python (`web/backend/`)
* Use explicit type annotations for function signatures and Pydantic schemas for request/response validation.
* Keep routers thin and place domain logic in service modules, following `.agents/skills/backend-architecture/SKILL.md`.
* Follow PEP 8 formatting conventions (`black` / `ruff`).

### 3. TypeScript / React (`web/frontend/` & `landing/`)
* Keep API clients modular under `lib/api/` and TypeScript interfaces under `lib/types/` (re-exported via `lib/api.ts` and `lib/types.ts`), matching backend Pydantic field names.
* Use React Server Components by default; add `"use client"` only when interactive browser state is required.
* Verify changes with `npx tsc --noEmit` and `npm run lint` (and `npm run build` for `landing/`).

### 4. Shell Scripts (`validator.sh`)
* Start scripts with `#!/usr/bin/env bash` and `set -euo pipefail`.
* Exit `0` when all checks pass and non-zero when any check fails, printing clear `✓` / `✗` feedback for learners.
* Keep validators fast (under 5 seconds), portable on standard Ubuntu/Debian containers, and read-only (never install packages inside a validator).

### 5. Platform Test Suites (`tests/`)
* Keep tests strictly isolated—never depend on or mutate a contributor's production `~/.tld` directory or live databases.
* Use deterministic assertions rather than arbitrary `sleep` calls.
* Do not run `make test-labs` unless explicitly requested by a maintainer, as it provisions Docker containers.