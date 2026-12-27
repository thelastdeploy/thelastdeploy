---
name: cli-architecture
description: >-
  Go CLI and Bubble Tea TUI architecture, command routing, local dev build, and
  verification standards for The Last Deploy CLI (agent/). Read before making CLI changes.
---

# The Last Deploy — CLI & TUI Architecture (`agent/`)

Use this skill whenever adding or modifying code in `agent/`.

---

## 1. Directory Structure

- `agent/main.go`: Entrypoint calling `cmd.Execute()`.
- `agent/cmd/`: Thin CLI subcommand handlers (`root.go`, `start.go`, `stop.go`, `attach.go`, `check.go`, `sync.go`, `list.go`, `status.go`, `workspace.go`, `login.go`, `logout.go`, `publish.go`, `pull.go`, `doctor.go`, `update.go`, `version.go`).
  - Keep `cmd/` focused on argument/flag parsing, user-facing output, and delegating to `internal/` packages.
- `agent/internal/`: Core domain logic:
  - `api/`: HTTP client & workspace API calls.
  - `builder/`: `tld pull` and `tld publish` curriculum packaging.
  - `cache/`: Local workspace curriculum cache (`~/.tld/workspaces/<org-slug>/challenges/`).
  - `config/`: Config loading, workspace context, and build-time `ldflags` (`BuildEnvironment`, `DefaultAPIBaseURL`, `DefaultConfigDirName`).
  - `contenthash/`: Deterministic hashing for curriculum bundles/validators.
  - `curriculum/`: Track/module/lab listing and lookup.
  - `device/`: Device authentication & local device key helpers.
  - `doctor/`: System diagnostics (Docker, network, tools, API).
  - `environment/`: Lab environment profiles (`tld-linux`, `tld-docker`, `tld-k8s`, `tld-nginx`, `tld-terraform`, `tld-git`).
  - `lab/`: Lab session lifecycle (`runner.go`, `session.go`).
  - `localserver/`: Local callback server for CLI auth.
  - `queue/`: Offline/queued result handling.
  - `runtime/`: Container runtime abstraction (`runtime/docker`).
  - `status/`: Compact status reporting.
  - `sync/`: `.tar.gz` bundle download/extraction and image pre-pulling.
  - `tui/`: Bubble Tea interactive terminal UI (`app.go`, `explorer*.go`, `layout.go`, `menu.go`, `output.go`, `syncview.go`, `workspace.go`, `styles.go`).
  - `ui/`: Shared Lipgloss terminal styles (`ui.HeaderTitle`, `ui.Accent`, `ui.Muted`, `ui.SectionHdr`).
  - `updater/`: Self-update logic (`--edge` and stable releases).
  - `validator/`: Executing `validator.sh` inside lab containers and signing results.

---

## 2. Standards & Conventions

1. **Learner-First Output:** Refer to the person running `tld` as a **learner** (never "user") in help text, prompts, and docs.
2. **Actionable Errors:** When a command fails (e.g., Docker not running, not logged in, no active lab), print a clear, actionable next step (e.g., `Run 'tld doctor'` or `Run 'tld login'`).
3. **Production vs Dev Isolation:** Never hardcode `localhost:9001` or `.tld-dev` in source—rely on `internal/config` defaults overridden by `Makefile` `DEV_LDFLAGS` (`make build-dev`).
4. **Safe File & Archive Handling:** Always sanitize tar/file paths against path traversal (`..`, absolute paths, symlinks) and bound copy sizes.
5. **Non-TTY Safety:** Commands invoked in non-interactive environments (`TLD_IN_CONTAINER=1` or non-TTY stdin/stdout) must degrade cleanly without hanging on Bubble Tea or interactive prompts.

---

## 3. Verification

Before finishing any `agent/` change, run:

```bash
make verify      # checks gofmt, go vet ./..., and go test ./...
make build-dev   # ensures ./bin/tld-dev compiles cleanly
```

