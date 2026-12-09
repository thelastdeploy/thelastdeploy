---
title: "tld list"
description: "List synced tracks, modules within a track, or sections and labs within a module."
section: "CLI"
---

`tld list` provides scoped, terminal-friendly curriculum listings without dumping hundreds of labs at once.

## Usage

```bash
# List all synced tracks with module and lab counts
tld list

# List modules in a specific track
tld list docker

# List sections and labs in a specific module
tld list docker-compose
```

## Behavior

- Reads exclusively from the active workspace's local cache (`~/.tld/workspaces/<org-slug>/challenges`).
- For interactive drill-down and `/` search, run `tld` and select **Browse Labs**.

