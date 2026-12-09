---
title: "Lab Lifecycle (start, attach, stop)"
description: "Provision, re-enter, and destroy disposable lab container environments."
section: "CLI"
---

The CLI manages disposable Docker lab environments directly from top-level subcommands (or interactively via **Browse Labs** in `tld`).

## Commands

### `tld start <lab-id>`
Provisions a disposable Docker container for `<lab-id>`, applies module shared seeds and lab setup commands, injects `/root/.tld/config.yaml` (preserving `active_org`) and `/root/.tld/device.key`, and opens an interactive shell.

```bash
tld start dkr-run-hello
```

### `tld attach`
Re-enters the shell of the currently running lab container (`~/.tld/session.json`).

```bash
tld attach
```

### `tld stop`
Stops and removes the active lab container, cleans up temporary resources, and clears `~/.tld/session.json`.

```bash
tld stop
```

## Related Commands

- `tld list [track|module-id]` — browse synced tracks, modules, and labs.
- `tld check` — run the lab validator inside or outside the container and submit XP.
- `tld status` — view active lab container details and elapsed time.
