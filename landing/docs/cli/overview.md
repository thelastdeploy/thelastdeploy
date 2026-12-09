---
title: "CLI Overview & Quick Reference"
description: "CLI agent architecture, interactive TUI mode, installation methods, and core subcommand reference."
section: "CLI"
---

The TLD CLI (`tld`) is a Go binary (`v2.0.0`) that provides both an **interactive terminal UI** (`tld`) and scriptable subcommands to manage disposable Docker lab containers, run validators, sync multi-tenant workspaces, and publish custom curriculum.

## Installation

Install the compiled binary directly:

```bash
curl -fsSL https://install.thelastdeploy.com | sh
```

Or build from source using Go 1.25+:

```bash
git clone https://github.com/thelastdeploy/thelastdeploy.git
cd thelastdeploy
make install
```

## Interactive TUI vs. Subcommands

- Running `tld` with no arguments in an interactive terminal launches the **TUI** (`tld tui`).
- Passing any subcommand (`tld sync`, `tld start <lab-id>`, `tld check`, etc.) or piping `tld` in a non-TTY runs in standard CLI mode.

## Command Reference

| Command | Usage | Behavior |
| :--- | :--- | :--- |
| `tld` / `tld tui` | `tld` | Launches the interactive terminal UI (Home Menu, Browse Labs, Search, Sync, Workspace, Status, Doctor). |
| `tld login` | `tld login` | Initiates OAuth2 device authorization and saves token, username, and device key to `~/.tld/config.yaml`. |
| `tld logout` | `tld logout` | Revokes the session and clears saved credentials and active workspace metadata. |
| `tld workspace` | `tld workspace [switch <slug>]` | Lists available organization workspaces or switches the active workspace context. |
| `tld sync` | `tld sync [--all \| -m <mod> \| -l <lab>]` | Downloads workspace-scoped `.tar.gz` curriculum bundles with ETag caching. |
| `tld list` | `tld list [track \| module-id]` | Lists synced tracks, modules in a track, or sections and labs in a module. |
| `tld status` | `tld status` | Displays a compact summary of environment, auth, active lab, synced counts, and queued results. |
| `tld start` | `tld start <lab-id>` | Provisions a disposable Docker lab container and attaches an interactive shell. |
| `tld attach` | `tld attach` | Re-enters the active lab container shell. |
| `tld stop` | `tld stop` | Stops and removes the active lab container and session. |
| `tld check` | `tld check` | Executes the lab validator, signs the result with `device.key`, and submits XP. |
| `tld publish` | `tld publish <folder-path>` | Publishes a local module directory to the active workspace (requires `content.publish`). |
| `tld pull` | `tld pull <module-id>` | Pulls an official verified module for customization (non-platform workspaces with `content.publish`). |
| `tld doctor` | `tld doctor` | Checks Docker, `bash`, `python3`, `kind`, `kubectl`, config, sync status, and API reachability. |
| `tld update` | `tld update [--check \| --edge \| --force \| --version <tag>]` | Self-updates the `tld` binary with SHA-256 verification. |
| `tld version` | `tld version` | Prints CLI version, environment (`production`/`local dev`), and OS/arch. |
