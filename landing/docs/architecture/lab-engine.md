---
title: "Lab Engine & Container Isolation"
description: "How TLD provisions isolated Docker containers, propagates workspace context, and verifies solutions."
section: "Architecture"
---

The Lab Engine (`agent/internal/lab/`, `agent/internal/runtime/`, and `agent/internal/validator/`) provisions containerized lab environments on your local host using Docker.

## Container Isolation & Active Org Context

When `tld start <lab-id>` runs (or when you launch a lab from the `tld` TUI), the engine:

```mermaid
graph TD
    subgraph Docker Host Environment
        subgraph Isolated Lab Container: tld-lab-id
            TARGET["Lab Container<br/><i>(Configured with broken state)</i><br/>Env: TLD_ACTIVE_ORG"]
        end
        
        VAL["Validator Execution<br/><i>(validator.sh)</i>"]
        VAL -- docker exec --> TARGET
    end
```

## Isolation & Lifecycle Rules

1. **Per-Workspace Isolation:** Lab definitions are loaded strictly from `~/.tld/workspaces/<active_org>/challenges/` so labs from another organization cannot be started by accident.
2. **Active Org Propagation:** The container and `~/.tld/state.json` record `active_org` so completions always credit the workspace in which the lab was launched.
3. **Resource Capping & Cleanup:** Containers enforce configured runtime limits, and `tld stop` tears down the active container and clears `~/.tld/state.json`.

## Verification Pipeline (`tld check`)

When you run `tld check`:

1. The CLI executes `validator.sh` inside the active lab container.
2. Assertion output is formatted with `[ok]` and `[fail]` indicators.
3. If all assertions exit with status `0` (`[ok] PASSED`), the CLI signs the completion payload with `~/.tld/device.key` (HMAC-SHA256) and submits it to `POST /results` to credit XP in your active workspace.
4. If any check fails (`[fail] FAILED`), `tld check` prints the failing output without crediting XP.
