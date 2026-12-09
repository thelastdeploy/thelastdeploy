---
title: "tld status"
description: "Show a compact summary of environment, auth, active lab, and synced curriculum."
section: "CLI"
---

`tld status` displays an at-a-glance summary of your CLI environment without flooding the terminal.

## Usage

```bash
tld status
```

## Displayed Information

- **Environment:** `PRODUCTION` or `LOCAL DEV` and config directory path.
- **Auth & Workspace:** Signed-in username and active workspace slug.
- **Active Lab:** Running lab ID, module ID, elapsed time, container ID, and quick action hints (`tld attach`, `tld check`, `tld stop`).
- **Synced Content:** Total module/lab counts and per-track module counts.
- **Queue:** Number of pending offline lab submissions (if any).

