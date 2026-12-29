---
title: "CLI Agent Architecture"
description: "Go CLI structure, Bubble Tea TUI, per-workspace cache, and local filesystem state."
section: "Architecture"
---

The CLI (`agent/`) is a Go binary named `tld`. Running it with no arguments in a terminal opens the Bubble Tea TUI; subcommands work directly for scripting. Without a terminal, or inside a lab container, running `tld` alone prints help instead. Command routing is a plain `switch` in `cmd/root.go`.

## Source Code Organization (`agent/`)

```text
agent/
├── main.go          # Calls cmd.Execute()
├── cmd/             # Subcommand handlers
└── internal/
    ├── api/         # HTTP client with auth and workspace headers
    ├── builder/     # tld publish and tld pull
    ├── cache/       # Reading the synced curriculum
    ├── config/      # config.yaml and environment selection
    ├── contenthash/ # Deterministic content hashes
    ├── curriculum/  # Track, module, and lab listing
    ├── device/      # Device key storage
    ├── doctor/      # Readiness checks
    ├── environment/ # Lab environment profiles
    ├── lab/         # Lab lifecycle and session.json
    ├── localserver/ # Local helper HTTP server
    ├── queue/       # Offline result queue
    ├── runtime/     # Container runtime interface and Docker implementation
    ├── status/      # Status summary
    ├── sync/        # Bundle download, extraction, image pre-pull
    ├── tui/         # Interactive terminal UI
    ├── ui/          # Shared terminal styles
    ├── updater/     # Self-update from GitHub Releases
    └── validator/   # Running and signing validators
```

## Commands

| Command | Purpose |
| :--- | :--- |
| `login`, `logout` | Sign in through the browser, or remove saved credentials |
| `workspace`, `workspace switch <slug>` | List or change workspaces |
| `sync [--all \| -m <module-id> \| -l <lab-id>]` | Download curriculum |
| `list`, `status` | Browse synced content and see current state |
| `start <lab-id>`, `attach`, `check`, `stop` | Lab lifecycle |
| `publish <folder-path>`, `pull <module-id>` | Upload a module, or export an official one for customization |
| `doctor`, `update`, `version`, `help`, `tui` | Maintenance and help |

## Local State (`~/.tld/`)

Development builds (or `TLD_ENV=dev`) use `~/.tld-dev/`. `TLD_DIR` overrides the location.

```text
~/.tld/
├── config.yaml        # environment, api_base_url, device_key_path, challenges_dir,
│                      # auth_token, username, active_org, active_org_type
├── device.key         # Result signing key, issued at login (0600)
├── session.json       # Active lab, if any
├── queue/             # Signed results waiting to be sent
└── workspaces/
    └── <org-slug>/
        ├── .sync-etag # ETag of the last full sync
        └── challenges/
```

`TLD_API_URL` overrides the API address.

## Workspace Sync

A full sync extracts into a temporary directory and then swaps it in, so a failed download does not replace the existing cache. Module or lab syncs write into the existing cache. Every sync first tries to send queued results.

## Local Helper Server

While `tld start` is running, the CLI also runs a small HTTP server on port `7842` with health, status, session, check, and stop endpoints.

## Diagnostics (`tld doctor`)

* **System requirements:** Docker, `bash`, `python3`, `kind`, and `kubectl`.
* **TLD setup:** Config file, synced module and lab counts for the active workspace, and login state.
* **Connectivity:** The TLD API and GitHub.