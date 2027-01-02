# Landing & Docs Test Suite (`landing/`)

This directory contains verification tests for the landing site and learner documentation under `landing/`:

- `docs_validator.mjs` — Reusable validator for markdown YAML frontmatter (`title`, `description`, `section`), `landing/navigation.yaml` path/slug integrity, and internal doc/anchor links.
- `docs.test.mjs` — Validates all live docs in `landing/docs/`, `landing/navigation.yaml`, and `landing/lib/docs/navigation.ts`, plus isolated temp-fixture tests covering malformed frontmatter, missing files, duplicate slugs, and broken links/anchors.
- `markdown.test.mjs` — Verifies markdown URL sanitization and safe rendering in `landing/lib/docs/markdown.tsx`.
- `run.sh` — Runs ESLint (`npm run lint`), TypeScript typechecking (`npx tsc --noEmit`), and the full `node --test` suite.

## Running the Suite

Install dependencies in `landing/` once if not already present:

```bash
cd landing && npm install
```

Run the full landing verification suite (lint + typecheck + docs/markdown tests):

```bash
./tests/landing/run.sh
```

Or run only the Node test files directly:

```bash
node --test tests/landing/*.test.mjs
```

See [`AGENTS.md`](../../AGENTS.md) and [`.agents/skills/testing-standards/SKILL.md`](../../.agents/skills/testing-standards/SKILL.md) before contributing tests.
