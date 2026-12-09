---
title: "tld workspace"
description: "View available organization workspaces and switch your active CLI workspace."
section: "CLI"
---

`tld workspace` manages which organization workspace your CLI commands (`sync`, `start`, `check`, `publish`, `pull`) operate against.

## Usage

```bash
# List available workspaces, roles, and XP
tld workspace

# Switch active workspace
tld workspace switch <org-slug>
```

## Behavior

- Updates `active_org` and `active_org_type` in `~/.tld/config.yaml`.
- Each workspace stores its own synced curriculum under `~/.tld/workspaces/<org-slug>/challenges`, so switching workspaces isolates your labs and submissions cleanly.
- Roles and permissions are fetched live from the backend API.

