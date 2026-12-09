---
title: "tld config"
description: "Inspect and manage ~/.tld/config.yaml and workspace cache paths."
section: "CLI"
---

The TLD CLI automatically initializes and maintains `~/.tld/config.yaml` on first run.

## Directory Layout

```text
~/.tld/
├── config.yaml                  # Auth, API URL, and active workspace
├── device.key                   # HMAC key for signing lab results
├── session.json                 # Active lab container state (when running)
├── queue/                       # Offline queued lab results
└── workspaces/
    ├── tld/
    │   ├── .sync-etag           # ETag for incremental sync
    │   └── challenges/          # Synced modules for 'tld'
    └── <org-slug>/
        ├── .sync-etag
        └── challenges/          # Synced modules for '<org-slug>'
```

See [Configuration Reference](/docs/cli/configuration) for all supported YAML keys and environment variables.
