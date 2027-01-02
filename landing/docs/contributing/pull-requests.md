---
title: "Pull Request Guidelines"
description: "Branching, commit conventions, verification checks, and review expectations for TLD pull requests."
section: "Contributing"
---

## Before You Start

* **Request assignment first:** Comment on the issue you want to work on and wait for maintainer confirmation (one assignee per issue).
* **Keep PRs focused and meaningful:** Solve one clear problem per PR. Trivial single-line typo, whitespace, or comment-only PRs will be closed without merging.
* **Use learner-first language:** Refer to people learning on TLD as **learners** (never "users") in UI copy, CLI output, docs, and PR descriptions.

## PR Workflow

1. Fork the repository and create your branch from `dev`:
   ```bash
   git checkout -b feat/your-feature-name
   # or
   git checkout -b fix/the-thing-you-fixed
   ```
2. Make focused changes that follow [Coding Standards](/docs/contributing/coding-standards) and `AGENTS.md`.
3. Follow [Conventional Commits](https://www.conventionalcommits.org/) for commit messages and PR titles (`feat`, `fix`, `docs`, `test`, `chore`, `refactor`, `style`), for example:
   * `fix(frontend): preserve module filters during session revalidation`
   * `test(cli): add unit tests for validator and doctor`
   * `docs(contributing): update contributor guides to v2`
4. Run the verification checks for every component you touched and report only commands you actually ran after your final edit:
   * **Go CLI (`agent/`):** `make verify && make build-dev`
   * **Web Frontend (`web/frontend/`):** `cd web/frontend && npx tsc --noEmit && npm run lint`
   * **Landing & Docs (`landing/`):** `cd landing && npx tsc --noEmit && npm run build` (and `npm run lint` / `tests/landing/` checks)
   * **Backend (`web/backend/`):** restart `tld-backend`, check `curl -sf http://localhost:9001/health`, and run relevant tests under `tests/backend/`
   * **Validators:** run `tld check` against both a failing and passing lab state
5. Open a Pull Request targeting the **`dev`** branch with:
   * A clear summary of what changed and why (plus `Closes #<issue-number>` when applicable)
   * Verification output for the checks you ran
   * Screenshots for UI changes

## Review Cadence

Maintainers review issues and pull requests in batches **2–3 times a week** (typically evenings/weekends IST). Please allow 24–72 hours for a response. PRs with no response to review feedback for 14 days may be closed.