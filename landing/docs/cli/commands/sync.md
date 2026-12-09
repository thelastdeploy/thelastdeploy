---
title: "tld sync"
description: "Download workspace-scoped curriculum bundles with ETag caching and flush offline results."
section: "CLI"
---

`tld sync` flushes any queued offline lab results, downloads the active workspace's `.tar.gz` curriculum bundle from `/cli/sync/bundle`, and extracts it into `~/.tld/workspaces/<org-slug>/challenges`.

## Usage

```bash
tld sync
tld sync --all
tld sync -m <module-id>
tld sync -l <lab-id>
```

## Behavior

- **ETag Caching:** Full workspace syncs store an ETag in `~/.tld/workspaces/<org-slug>/.sync-etag` and send `If-None-Match` on subsequent runs, returning `Workspace '<slug>' is already up to date.` on `304 Not Modified`.
- **Workspace Isolation:** Each organization workspace maintains its own isolated cache directory under `~/.tld/workspaces/<org-slug>/challenges`.
- **Image Pre-Pull:** Missing lab Docker images are quietly pre-pulled in the background after syncing.

