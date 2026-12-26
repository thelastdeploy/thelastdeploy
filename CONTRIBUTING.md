# Contributing to The Last Deploy

First off — thank you for taking the time to contribute! 🎉

TLD is built in public and every meaningful contribution matters — whether it's refining the learner experience, building platform test suites, improving documentation, hardening security, or fixing bugs.

This guide explains how to get involved.

---

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Contribution Quality & Anti-Spam Policy](#contribution-quality--anti-spam-policy)
- [Ways to Contribute](#ways-to-contribute)
- [Project Structure](#project-structure)
- [Development Setup](#development-setup)
- [Submitting a Pull Request](#submitting-a-pull-request)
- [Writing a Lab](#writing-a-lab)
- [Writing a Validator](#writing-a-validator)
- [Commit Convention](#commit-convention)
- [Reporting Bugs](#reporting-bugs)
- [Requesting Features](#requesting-features)

---

## Code of Conduct

This project follows our [Code of Conduct](./CODE_OF_CONDUCT.md). By participating, you agree to uphold these standards. Please report unacceptable behaviour to the maintainers.

---

## Contribution Quality & Anti-Spam Policy

To keep reviews meaningful for everyone:

- **No low-effort or spam PRs:** Trivial single-line typo, whitespace, or comment-only PRs will be closed without merging. Group documentation improvements into a cohesive, meaningful PR.
- **No unverified AI PRs:** If you use AI tools, you must read [`AGENTS.md`](./AGENTS.md) first, personally review every line, and run local verification before opening a PR. Unverified, hallucinated, or off-architecture AI PRs will be closed.
- **Focus on refinement over major new features:** Unless discussed with maintainers in an issue first, prioritize learner experience (UX), performance, documentation, security, bug fixes, and platform test suites.
- **Learner-first language:** Across UI copy, CLI output, and docs, always refer to people learning on TLD as **learners** (never "users").

---

## Ways to Contribute

You don't need to write code to contribute. Here's everything we welcome:

| Type | Examples |
|------|---------|
| 🐛 **Bug fixes** | Fix broken validators, CLI edge cases, UI bugs |
| 📖 **Labs** | New hands-on labs for existing or new tracks |
| ✅ **Validators** | Improve or add `validator.sh` scripts for labs |
| 📝 **Docs** | Improve README, contributing guide, lab `content.md` files |
| 🎨 **Design** | Landing page, web dashboard UI improvements |
| 💬 **Community** | Help others on Discord, triage issues |
| 🔍 **Testing** | Report bugs, test validators on different systems |

---

## Project Structure

```
/
├── agent/          # tld CLI (Go) — Bubble Tea TUI, workspace sync, runtime, validator
├── web/
│   ├── backend/    # FastAPI REST API (routers, services, settings, onboarding, analytics)
│   └── frontend/   # Multi-tenant Next.js dashboard (lib/api, lib/types, components/org, components/platform)
├── landing/        # Marketing site & documentation platform (Next.js)
├── tests/          # Test suites (labs/, backend/, frontend/, landing/, cli/)
└── AGENTS.md       # Master routing guide for AI-assisted development
```

---

## Development Setup

### ⚡ Fast Track: One-Command Isolated Local Docker Setup (Recommended)

Contributors do **not** need to manually set up local databases or execute migrations. Run the complete isolated local stack with:

```bash
make dev-up     # Starts Postgres 16, Backend API, Frontend UI, Landing/Docs & Mailpit
make dev-logs   # Stream logs for all containers
make dev-down   # Tear down local containers
```

- **Frontend Platform UI:** [http://localhost:9000](http://localhost:9000) (`http://<slug>.org.localhost:9000` for organization workspaces)
- **Backend API:** [http://localhost:9001](http://localhost:9001)
- **Landing & Docs:** [http://localhost:9002](http://localhost:9002)
- **Mailpit (Dev Email Catcher):** [http://localhost:9003](http://localhost:9003)

> **Architecture Conventions:** Backend changes follow `.agents/skills/backend-architecture/SKILL.md` (layered routers & services) and frontend changes follow `.agents/skills/frontend-architecture/SKILL.md` (centralized API/types, RBAC gating, architectural matrix UI).

---

### Manual Setup (Without Docker)

#### Prerequisites

- Go 1.21+
- Node.js 18+
- Python 3.11+
- Docker 24+

#### CLI (agent)

```bash
make build          # builds to ./bin/tld
make install        # builds + installs to /usr/local/bin
```

#### Web backend

```bash
cd web/backend
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload
```

#### Web frontend

```bash
cd web/frontend
npm install && npm run dev
```

#### Landing page

```bash
cd landing
npm install && npm run dev    # http://localhost:3002
```

---

## Submitting a Pull Request

1. **Fork** the repository and create your branch from `main`:
   ```bash
   git checkout -b feat/your-feature-name
   # or
   git checkout -b fix/the-thing-you-fixed
   ```

2. **Make your changes.** Keep PRs focused — one concern per PR.

3. **Test your changes:**
   - For the CLI (`agent/`): `make verify && make build-dev`
   - For the web frontend / landing: `npx tsc --noEmit` and verify in browser
   - For the backend: restart `tld-backend` and run your tests under `tests/backend/`
   - For validators: run `tld check` against a passing and failing state

4. **Follow the [commit convention](#commit-convention).**

5. **Open a Pull Request** against `main` with:
   - A clear title (`feat: add nginx reverse proxy lab`)
   - What changed and why
   - Screenshots for UI changes
   - Steps to test (especially for validators)

6. A maintainer will review your PR. Please be responsive to feedback — PRs with no response for 14 days may be closed.

---

## Writing a Lab

Curriculum is stored in PostgreSQL and authored either through the web **Curriculum Builder** or locally with `tld pull <module-id>` and `tld publish <dir>` (requires `content.publish` permission in the active workspace).

### Module & Lab directory structure (for `tld pull` / `tld publish`)

```
<module-id>/
├── module.json
└── sections/
    └── <section-id>/
        ├── content.md                  # Teaching content
        └── labs/
            └── <lab-id>/               # e.g. dkr-fix-broken-container-network
                ├── lab.json            # Lab metadata & hints
                ├── README.md           # Lab instructions shown to the learner
                └── validator.sh        # Automated checker
```

### README.md format

```markdown
# Lab Title

## Objective
One sentence describing the goal.

## Background
Brief context the learner needs.

## Your Task
Numbered steps or a clear problem statement.

## Hints
Optional — spoiler-tagged hints.

## Validation
Run `tld check` to verify your solution.
```

### Naming conventions

- Lab IDs use the track prefix: `lnx-` (Linux), `dkr-` (Docker), `git-` (Git), `k8s-` (Kubernetes)
- Use kebab-case: `dkr-fix-broken-dockerfile`
- Keep names short but descriptive

---

## Writing a Validator

Validators are `validator.sh` bash scripts that exit `0` on pass and non-zero on fail.

### Rules

- **Be specific** — test exactly what the lab asks for, not a workaround
- **Be fast** — validators should complete in < 5 seconds
- **Be informative** — print clear pass/fail messages with `echo`
- **Be portable** — assume a standard Linux environment (Ubuntu/Debian)
- **Do not install anything** — validators must not modify the system

### Template

```bash
#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
  local description="$1"
  local result="$2"   # 0 = pass, 1 = fail

  if [ "$result" -eq 0 ]; then
    echo "✓ $description"
    PASS=$((PASS + 1))
  else
    echo "✗ $description"
    FAIL=$((FAIL + 1))
  fi
}

# --- Your checks below ---

# Example: check nginx is running
nginx_running=0
systemctl is-active --quiet nginx 2>/dev/null || nginx_running=1
check "nginx service is running" "$nginx_running"

# --- Summary ---
echo ""
echo "Results: $PASS passed, $FAIL failed"

[ "$FAIL" -eq 0 ] && exit 0 || exit 1
```

---

## Commit Convention

We follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <short description>

[optional body]
```

| Type | When to use |
|------|------------|
| `feat` | New lab, new feature, new validator |
| `fix` | Bug fix in validator, CLI, or UI |
| `docs` | Documentation only |
| `chore` | Build scripts, deps, CI |
| `refactor` | Code change with no behaviour change |
| `style` | Formatting, CSS, whitespace |
| `test` | Adding or improving tests |

**Examples:**
```
feat(curriculum): add dkr-fix-broken-container-network lab
fix(validator): correct nginx port check in linux-networking
docs: update contributing guide with validator template
chore(deps): bump next to 16.2.6
```

---

## Reporting Bugs

Please open an issue using the **Bug Report** template. Include:

- What you expected to happen
- What actually happened
- Steps to reproduce
- Your OS, Docker version, and `tld --version` output
- Relevant log output

---

## Requesting Features

Open an issue using the **Feature Request** template. Please search existing issues first — your idea may already be tracked.

---

## Questions?

- **Discord**: [Join the server](https://discord.gg/tgShvdV8f)
- **GitHub Discussions**: For longer-form questions and ideas
- **Issues**: For bugs and concrete feature requests

Thank you for being part of The Last Deploy. 🚀
