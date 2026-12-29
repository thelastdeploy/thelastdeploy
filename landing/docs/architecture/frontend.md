---
title: "Frontend Dashboard Architecture"
description: "Multi-tenant Next.js App Router structure, subdomain routing, RBAC gating, and architectural matrix UI."
section: "Architecture"
---

The TLD frontend (`web/frontend/`) is a multi-tenant Next.js web application, served on port 9000 in local development. It covers learning, workspace management, cohorts, and platform administration.

## Technology Stack

* **Framework:** Next.js 16 (App Router), React 19, TypeScript
* **Styling and UI:** Tailwind CSS v4, Radix UI primitives, Lucide icons
* **Markdown:** `react-markdown` with `remark-gfm`
* **Charts:** Recharts

The visual style is an "architectural matrix": square corners and flat grids separated by divider lines, with light and dark themes.

## Workspace Routing

The frontend reads the active workspace from the hostname:

| Workspace | Production | Local development |
| :--- | :--- | :--- |
| Default platform (`tld`) | `app.thelastdeploy.com` | `localhost:9000` |
| Organization | `<slug>.org.thelastdeploy.com` | `<slug>.org.localhost:9000` |

API requests carry the workspace in the `X-Organization-Slug` header. When switching to another origin, `buildOrgHandoffUrl` (in `lib/api/client.ts`) passes the workspace and session token in the URL fragment, which the destination stores and then removes from the address bar.

## Code Organization (`web/frontend/`)

* `app/`: Pages, including `dashboard/`, `modules/`, `paths/`, `cohorts/`, `org/[slug]/`, `platform/`, `profile/`, `select-org/`, `cli/verify/`, and the sign-in, registration, and invitation flows.
* `components/`: `auth/`, `dashboard/`, `modules/`, `org/`, `platform/`, `profile/`, `shared/`, and `ui/`. Workspace management tabs are in `components/org/tabs/`.
* `lib/api/`: API clients (`auth`, `modules`, `org`, `onboarding`, `platform`, `client`).
* `lib/types/`: TypeScript interfaces that mirror backend schemas.
* `lib/auth.tsx` and `lib/auth/`: Session context, OAuth, and organization permission helpers.
* `lib/hooks/` and `hooks/`: Shared React hooks.

## RBAC in the UI

Tabs and actions are shown according to the permission keys on the learner's or staff member's membership, not role names. This is for usability only: the backend enforces every permission.

## Reading Completion Tracking

Lessons are read on the module page (`/modules/[id]`). A signed-in learner completes a section by scrolling to the bottom of it and, if it has labs, completing all of them. The frontend then calls `POST /modules/{module_id}/sections/{section_id}/complete`, which records the completion and awards section XP.

## Curriculum Authoring

Modules are authored as local files and uploaded with `tld publish`. The workspace curriculum and learning path screens manage which modules a workspace offers and their order.