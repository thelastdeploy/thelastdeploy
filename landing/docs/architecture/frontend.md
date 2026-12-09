---
title: "Frontend Dashboard Architecture"
description: "Multi-tenant Next.js App Router structure, subdomain routing, RBAC gating, and architectural matrix UI."
section: "Architecture"
---

The TLD Frontend (`web/frontend/`) is a multi-tenant Next.js (App Router) web application running on port 9000. It serves the learning dashboard, workspace administration, cohort management, and Curriculum Builder.

## Technology Stack

* **Framework:** Next.js (App Router), React 19, TypeScript
* **Styling & UI:** TailwindCSS v4, Radix UI primitives, Lucide React icons, Architectural Matrix UI layout
* **Code Editor:** CodeMirror 6 (`@uiw/react-codemirror` with One Dark theme)
* **Markdown Rendering:** `react-markdown` + `remark-gfm`

## Multi-Tenant Subdomain Routing

The frontend resolves the active organization from the request hostname:

* **Default Platform Org (`tld`):** Served at `https://app.thelastdeploy.com` (`http://localhost:9000` in local dev).
* **Organization Workspaces:** Served at `https://<slug>.org.thelastdeploy.com` (`http://<slug>.org.localhost:9000` in local dev).
* **Workspace Switching (`buildOrgHandoffUrl`):** Switching workspaces in the navbar or workspace selector constructs a cross-subdomain handoff URL via `buildOrgHandoffUrl`, transferring the authenticated session cleanly to the target `<slug>.org.*` origin.

## Code Organization (`web/frontend/`)

* `app/`: App Router pages (`modules/`, `paths/`, `cohorts/`, `platform/`, `builder/`, `dashboard/`, `cli/verify/`, `settings/`).
* `lib/api/`: Centralized domain-split API clients (`auth`, `modules`, `orgs`, `cohorts`, `platform`, etc.).
* `lib/types/`: Shared TypeScript interfaces matching backend Pydantic schemas.
* `lib/auth/` & `lib/hooks/`: Session context, permission checks, and RBAC UI gating.
* `components/`: Modular UI components organized under `auth/`, `dashboard/`, `modules/`, `org/`, `platform/`, `profile/`, `shared/`, and `ui/`.

## Reading Completion Tracking

When a user opens a lesson section (`/modules/[moduleId]/[sectionId]`), the frontend tracks scroll progress and sends `POST /modules/{moduleId}/sections/{sectionId}/complete` to record completion and award section XP.
