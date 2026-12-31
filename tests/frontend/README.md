# Frontend Test Suite (`web/frontend/`)

This directory is reserved for the Next.js web application test suite (component, RBAC gating, and end-to-end learner flow tests).

See [`AGENTS.md`](../../AGENTS.md) and [`.agents/skills/testing-standards/SKILL.md`](../../.agents/skills/testing-standards/SKILL.md) before contributing tests.


## Modules filter/session regression

The browser suite uses synthetic modules, learner/session and permission responses. It does not start the backend, contact production, or use a real learner account.

From the repository root, start the frontend on a dedicated loopback port:

```sh
cd web/frontend
npm ci
NEXT_PUBLIC_API_URL=http://127.0.0.1:19414 NEXT_TELEMETRY_DISABLED=1 npm run dev -- --hostname 127.0.0.1 --port 19413
```

In another terminal, from the repository root (Node.js 20 or newer for the test driver):

```sh
npm --prefix tests/frontend ci
# Point CHROME_PATH at your installed Chrome/Chromium, or install Playwright Chromium.
CHROME_PATH="/path/to/chrome" npm --prefix tests/frontend run test:modules
```

Without a local Chrome/Chromium, run `npm --prefix tests/frontend exec -- playwright-core install chromium` once and omit `CHROME_PATH`.

Optional: set `TLD_SCREENSHOT_DIR` to a temporary directory for behavioral screenshots. The test
intercepts all browser API calls to the mock URL; do not run a real backend there. If changing
the ports, set `TLD_FRONTEND_URL` and `TLD_MOCK_API_URL` to match the frontend and build environment.
