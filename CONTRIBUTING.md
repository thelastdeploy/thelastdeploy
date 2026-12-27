# Contributing to The Last Deploy

First off — thank you for taking the time to contribute! 🎉

Even if this is your **first open-source contribution**, you are welcome here. A large codebase shouldn't feel off-limits to beginners — this guide walks you through everything step by step so you can get your local environment running smoothly and pick up a meaningful issue.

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
- **One assignee per issue:** Comment on an issue to request assignment before coding, and wait for maintainer confirmation. Unassigned PRs or duplicate PRs for an already-assigned issue may be closed.
- **Learner-first language:** Across UI copy, CLI output, and docs, always refer to people learning on TLD as **learners** (never "users").

> **Maintainer Review Schedule:** Maintainers review issues and PRs in batches **2–3 times a week** (evenings/weekends IST). Please allow 24–72 hours for a response — no need to tag or DM maintainers for faster reviews.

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

You do **not** need to be an expert in every part of the stack to contribute. Pick the area you're interested in (Web Frontend, Landing/Docs, Backend API, or Go CLI) and follow the steps below.

### Step 1: Fork & Clone

1. Click **Fork** on GitHub to create your own copy of `thelastdeploy/thelastdeploy`.
2. Clone your fork and enter the project directory:
   ```bash
   git clone https://github.com/<your-username>/thelastdeploy.git
   cd thelastdeploy
   ```

---

### Step 2: Prerequisites

What you need depends on what you're working on:

- **For the full local web stack (easiest):** `Docker` (24+), `Docker Compose`, and `Make`
- **If editing the Go CLI (`agent/`):** `Go` 1.25+
- **If running Frontend/Landing outside Docker:** `Node.js` 18+ and `npm`
- **If running Backend outside Docker:** `Python` 3.11+

---

### Step 3: Start the Local Stack with One Command (Recommended)

Contributors do **not** need to manually install Postgres or configure databases. Run the complete isolated local stack with:

```bash
make dev-up     # Starts Postgres 16, Backend API, Frontend UI, Landing/Docs & Mailpit
```

> **First-time note:** The first `make dev-up` builds the local Docker images and may take a couple of minutes. Subsequent starts are fast.

Once running, open these local endpoints in your browser:

- **Web Dashboard (Frontend):** [http://localhost:9000](http://localhost:9000) (`http://<slug>.org.localhost:9000` for organization workspaces)
- **Backend API & Swagger Docs:** [http://localhost:9001](http://localhost:9001) / [http://localhost:9001/docs](http://localhost:9001/docs)
- **Landing & Documentation Site:** [http://localhost:9002](http://localhost:9002)
- **Mailpit (Local Email Catcher):** [http://localhost:9003](http://localhost:9003) — catches all signup verification, password-reset, and invitation emails locally so you never need real SMTP credentials.

Useful Docker stack commands:
```bash
make dev-logs     # Stream live logs from all containers
make dev-migrate  # Run Alembic database migrations (if needed)
make dev-down     # Stop containers (keeps your local DB data)
make dev-clean    # Stop containers and wipe local DB volumes for a fresh start
```

---

### Step 4: Build & Run the Dev CLI (`agent/`)

If you're working on the Go CLI or TUI, use the **dev build** so it talks to your local backend (`http://localhost:9001`) and uses an isolated `~/.tld-dev` folder:

```bash
make build-dev           # Compiles ./bin/tld-dev
./bin/tld-dev doctor     # Checks your local system & Docker setup
make verify              # Runs gofmt check, go vet ./..., and go test ./...
```

---

### Manual Setup (Only if Developing Outside Docker)

If you prefer running a single service directly on your host:

#### Web backend (`web/backend/`)

```bash
cd web/backend
cp .env.example .env     # Fill in DATABASE_URL pointing to your Postgres instance
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
alembic upgrade head
uvicorn main:app --reload --port 9001
```

#### Web frontend (`web/frontend/`)

```bash
cd web/frontend
npm install
NEXT_PUBLIC_API_URL=http://localhost:9001 npm run dev -- -p 9000
```

#### Landing & docs (`landing/`)

```bash
cd landing
npm install
npm run dev              # Runs on http://localhost:3002 (or pass -p 9002)
```

---

### Quick Troubleshooting for First-Time Contributors

- **Port already in use (`9000`–`9003` or `5432`):** Check if another local service or Postgres instance is using the port and stop it before running `make dev-up`.
- **Where do verification/reset emails go?** Open Mailpit at [http://localhost:9003](http://localhost:9003) — every email sent by the local backend appears there.
- **Backend changes not reflected?** Restart the backend container with `docker restart tld-backend`.
- **Stuck on setup?** Ask in [Discord](https://discord.gg/JGgu4QTB8G) or comment on the issue you're working on—maintainers and fellow contributors are happy to help!

> **Architecture Conventions:** Read [`AGENTS.md`](./AGENTS.md) before making changes—it routes you to the exact architecture guide for `web/backend/`, `web/frontend/`, `landing/`, `agent/`, and `tests/`.

---

## Submitting a Pull Request

1. **Fork** the repository and create your branch from `dev`:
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

5. **Open a Pull Request** against `dev` with:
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

- **Discord**: [Join the server](https://discord.gg/JGgu4QTB8G)
- **GitHub Discussions**: For longer-form questions and ideas
- **Issues**: For bugs and concrete feature requests

Thank you for being part of The Last Deploy. 🚀
