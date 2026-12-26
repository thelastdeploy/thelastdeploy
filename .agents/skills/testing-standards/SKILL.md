---
name: testing-standards
description: >-
  Repository testing structure, isolation rules, and quality standards across
  tests/backend/, tests/frontend/, tests/landing/, tests/cli/, and tests/labs/.
  Read before adding or modifying any test suite.
---

# The Last Deploy — Testing Standards

Use this skill whenever designing, adding, or updating tests under `tests/` or `agent/`.

---

## 1. Directory Layout

All platform and curriculum test suites live under `tests/`:

- `tests/labs/` — Automated lab scenario runner (`run.sh`) and positive learner journeys (`tests/labs/labs/<track>/...`).
- `tests/backend/` — FastAPI backend unit & integration tests.
- `tests/frontend/` — Next.js web application unit, component, & E2E tests.
- `tests/landing/` — Landing page & documentation lint, frontmatter, & link checks.
- `tests/cli/` — CLI integration & TUI tests (Go unit tests also live alongside source as `*_test.go` in `agent/`).

---

## 2. Core Testing Rules

1. **Isolation First:** Tests must never mutate or depend on a contributor's production `~/.tld` config or live production databases. Use isolated temp dirs, mocked transports, or dedicated test fixtures/containers.
2. **Deterministic Assertions:** Avoid arbitrary `sleep` calls in tests. Poll with short timeouts/retries or use deterministic state transitions.
3. **Meaningful Coverage:** Test real behaviour, edge cases, RBAC boundaries, and error paths—not trivial getters or mock-only tautologies.
4. **No Lab Suite Runs Without Trigger:** Never run `make test-labs` unless explicitly requested by the maintainer, as it provisions Docker containers.
5. **Report Exact Scope:** When summarizing test results in a PR, state the exact command run, how many tests passed/failed, and any mocked or skipped scope.

