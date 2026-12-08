---
name: frontend-architecture
description: >-
  Frontend architecture, API/types organization, architectural matrix UI design, theming,
  and RBAC gating standards for The Last Deploy (web/frontend and landing). Read before making frontend changes.
---

# The Last Deploy — Frontend & Landing Architecture Standards

Use this skill whenever adding or modifying code in `web/frontend/` or `landing/`.

---

## 1. Directory & Code Organization (`web/frontend/`)

- `app/`: Next.js 16 App Router pages (`org/[slug]/page.tsx`, `org/[slug]/cohorts/...`, `org/[slug]/paths/...`, `org/[slug]/roles/...`, `cohorts/`, `paths/`, `modules/`, `platform/`, `login/`, `register/`).
- `components/`:
  - `components/org/tabs/`: One file per Manage Workspace tab (`overview-tab.tsx`, `members-tab.tsx`, `roles-tab.tsx`, `invitations-tab.tsx`, `access-requests-tab.tsx`, `cohorts-tab.tsx`, `learning-paths-tab.tsx`, `curriculum-tab.tsx`, `settings-tab.tsx`, `audit-tab.tsx`). Keep tab state/handlers in `org/[slug]/page.tsx` or dedicated subcomponents rather than monolithic JSX.
  - `components/org/modals/`: Workspace modal dialogs (`adopt-module-modal.tsx`, `invite-modal.tsx`, etc.).
  - `components/org/cohorts/`: Cohort-specific components (`cohort-roster-manager.tsx`).
  - `components/shared/`: Reusable primitives (`kpi-strip.tsx`, `empty-state.tsx`, `modal.tsx`).
  - `components/ui/`: Base UI primitives (`button.tsx`, `input.tsx`, `select.tsx`, `number-stepper.tsx`).
- `lib/`:
  - `lib/api/`: Modular API clients (`org.ts`, `auth.ts`, `modules.ts`, `platform.ts`, `client.ts`) re-exported from `lib/api.ts`.
  - `lib/types/`: Domain TypeScript interfaces (`org.ts`, `auth.ts`, `module.ts`, `platform.ts`) re-exported from `lib/types.ts`. Always match backend Pydantic schema field names exactly.
  - `lib/permissions.ts`: `hasOrgPerm`, `hasPlatformPerm`, `checkCanManageWorkspace`.

---

## 2. Visual Design & Architectural Matrix Rules

1. **Sharp Architectural Geometry (`0px` radius)**:
   - Avoid rounded "glass card" clutter (`rounded-xl`, `rounded-2xl`, `card-glass`, heavy `box-shadow`s).
   - Use flat architectural grids separated by `matrix-line-h` (horizontal dividers) and `matrix-line-v` (vertical dividers) or `divide-y divide-border`.
   - Ensure CSS grid columns match the divider positions (e.g. `grid-cols-1 md:grid-cols-2` with `left-1/2`, or `grid-cols-1 lg:grid-cols-3` with `left-1/3` and `left-2/3` — never use `auto-fit` with `minmax()` alongside percentage divider lines).
2. **Light & Dark Theme Contrast**:
   - Primary accent buttons: use `bg-[var(--accent-primary)] text-white dark:text-black` so text/icons stay high-contrast in both light mode (white on green) and dark mode (black on bright green).
   - Destructive/reject outline buttons: use `text-red-600 dark:text-red-400 hover:bg-red-500/10`.
   - Terminal/code preview blocks on light pages must have an explicit dark surface (`#0a0a14`) and light text (`#f8fafc`, `#e2e8f0`, `#94a3b8`).

---

## 3. RBAC & Limit Enforcement in UI

- Gate workspace tabs, buttons, and actions using `hasOrgPerm(user, org, ...)` / `hasPlatformPerm(user, ...)` — never rely on hardcoded role names like `"owner"` or `"admin"`.
- Disable action buttons when org limits are reached (e.g., disable **New Cohort** when `activeCohortsCount >= maxActiveCohorts`) in addition to backend enforcement.

---

## 4. Verification

- Typecheck inside the running containers before finishing:
  - `docker exec tld-frontend ./node_modules/.bin/tsc --noEmit`
  - `docker exec tld-landing ./node_modules/.bin/tsc --noEmit`
- If `landing/` production container was updated, rebuild with:
  - `docker compose -f infra/local/docker-compose.yml up -d --build landing`

