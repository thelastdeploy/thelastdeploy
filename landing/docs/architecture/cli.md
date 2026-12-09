---
title: "CLI Agent Architecture"
description: "Go CLI agent structure, Bubble Tea TUI, per-workspace cache, and local filesystem state."
section: "Architecture"
---

The CLI agent (`agent/`) is a compiled Go binary (`tld` v2.0.0) built with Cobra and Bubble Tea. Running `tld` with no arguments launches the interactive TUI; all subcommands also work directly for scripting and quick workflows.

## Source Code Organization (`agent/`)

```text
agent/
├── main.go                     # Entry point calling cmd.Execute()
├── cmd/                        # Thin Cobra command wrappers (tui, sync, list, start, check, stop, workspace, publish, pull, etc.)
└── internal/                   # Modular domain packages
    ├── tui/                    # Interactive Bubble Tea TUI (menu, browser, workspace switcher, doctor, sync views)
    ├── api/                    # HTTP client for TLD backend API
    ├── builder/                # Module packaging & export (tld publish / tld pull)
    ├── cache/                  # Local workspace bundle cache & ETag handling
    ├── config/                 # ~/.tld/config.yaml & state.json management
    ├── contenthash/            # Content hashing for bundle & module integrity
    ├── curriculum/             # Track/module/section/lab hierarchy loader
    ├── device/                 # ~/.tld/device.key generation & HMAC signing
    ├── doctor/                 # System, config, and API readiness checks
    ├── environment/            # Prod vs local dev environment resolution
    ├── lab/                    # Active lab state & container orchestration
    ├── localserver/            # Local helper server for lab interactions
    ├── queue/                  # Offline/retry submission queue
    ├── runtime/                # Docker CLI/container lifecycle wrapper
    ├── status/                 # Compact status & workspace summary builder
    ├── sync/                   # PostgreSQL .tar.gz bundle download & extraction
    ├── ui/                     # Shared ANSI colors & ASCII formatting helpers
    ├── updater/                # GitHub Releases self-updater (tld update)
    └── validator/              # validator.sh execution & assertion parsing
```

## Local State Layout (`~/.tld/`)

The CLI maintains state under `~/.tld/` (or `~/.tld-dev/` when `TLD_ENV=dev`):

```text
~/.tld/
├── config.yaml                 # Environment, API URL, auth token, username, active_org, active_org_type
├── device.key                  # Paired device HMAC signing key (0600)
├── state.json                  # Currently active lab container & workspace metadata
└── workspaces/
    └── <org-slug>/             # Isolated per-workspace directory
        ├── bundle.etag         # Cached ETag from GET /cli/sync/bundle
        └── challenges/         # Extracted modules, sections, README.md, and validator.sh
```

## Local Environment Diagnostics (`tld doctor`)

Running `tld doctor` (or `[d] System Doctor` in the TUI) checks:

1. **System Requirements:** Docker daemon status, `bash`, `python3`, `kind`, and `kubectl`.
2. **TLD Setup:** `~/.tld/config.yaml`, synced module/lab counts for `active_org`, and authentication state.
3. **Connectivity:** Reachability of the TLD API and GitHub Releases.
