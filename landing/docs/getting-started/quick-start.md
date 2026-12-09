---
title: "Quick Start"
description: "Install the CLI, sync your workspace, and solve your first lab environment."
section: "Getting Started"
---

This guide gets the TLD CLI installed on your machine and walks through syncing, running, and validating your first lab.

<Callout variant="info" title="No account required to browse" text="You can explore the CLI and run `tld doctor` right away. Run `tld login` and `tld sync --all` to authenticate and download labs for your active organization workspace." />

## 1. Install the CLI Agent

Run the installation script to download the compiled `tld` binary for your OS and architecture into `/usr/local/bin/tld`:

```bash
curl -fsSL https://install.thelastdeploy.com | sh
```

Verify that the binary is installed and reachable in your PATH:

```bash
tld version
# Expected output: tld CLI v2.0.0 (linux/amd64)
```

## 2. Verify Your Docker Environment

TLD requires a running Docker daemon. Run `tld doctor` to check if your user account has access to the Docker socket:

```bash
tld doctor
```

If `tld doctor` reports that your user lacks Docker permissions, add your user to the `docker` group:

```bash
sudo usermod -aG docker $USER
newgrp docker
```

## 3. Sign In and Sync Your Workspace

Authenticate with your TLD account and download the latest modules and labs for your active workspace:

```bash
tld login
tld sync --all
```

If you belong to multiple organizations, switch between them anytime with `tld workspace switch <slug>`.

## 4. Browse and Start a Lab

Launch the interactive TUI to browse tracks, modules, and labs (press `/` to search):

```bash
tld
```

Or use direct CLI commands to list and start a lab:

```bash
tld list docker
tld start dkr-start-stopped-container
```

The CLI provisions an isolated Docker container for the lab and drops you into its shell.

## 5. Validate and Clean Up

Inside the lab container, investigate and apply your fix. When ready, run `tld check` from your host terminal (or inside the TUI):

```bash
tld check
```

If all assertions pass (`[ok] PASSED`), your completion is signed and submitted to credit XP in your active workspace. When finished, stop and clean up the lab container:

```bash
tld stop
```
