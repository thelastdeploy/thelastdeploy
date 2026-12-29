---
title: "Lab Engine & Container Isolation"
description: "How TLD creates lab containers, keeps workspaces separate, and verifies solutions."
section: "Architecture"
---

The lab engine (`agent/internal/lab/`, `agent/internal/runtime/`, and `agent/internal/validator/`) runs labs as disposable Docker containers on the learner's machine.

## Environment Profiles

| Profile | Image (`ghcr.io/thelastdeploy/…`) | Used for |
| :--- | :--- | :--- |
| `tld-ubuntu` (default) | `tld-ubuntu:latest` | General Linux labs |
| `tld-dind` | `tld-dind:latest` | Labs that need a Docker daemon |
| `tld-kind` | `tld-kind:latest` | Kubernetes labs |

An unknown profile name falls back to `tld-ubuntu`.

## Starting a Lab

`tld start <lab-id>` (or choosing a lab in the TUI) does the following:

```mermaid
graph TD
    A["Find lab in the active workspace cache"] --> B["Create container tld-lab-&lt;lab-id&gt;"]
    B --> C["Copy in tld, validator, config, device key, session"]
    C --> D["Stage starter files in /workspace"]
    D --> E["Run module and lab seed commands"]
    E --> F["Write ~/.tld/session.json and open a shell"]
```

For a module that is not verified, the CLI first warns that it may run arbitrary commands and asks for confirmation.

## Isolation and Lifecycle

* **Per-workspace content:** Labs are loaded from `~/.tld/workspaces/<org-slug>/challenges/` for the active workspace.
* **One lab at a time:** Stop the running lab before starting another.
* **Privileges:** The containers are **not a security sandbox**. All three profiles run with `--privileged` and mount the host cgroup filesystem, and no CPU or memory limits are set. Only run labs from authors you trust.
* **Credentials:** The container receives a copy of the CLI config (including the auth token) and the device key, so that `tld check` works inside it.
* **Networking:** Containers join the `tld-net` Docker network. A local image mirror container (`tld-registry-mirror`) is started when possible.
* **Cleanup:** `tld stop` removes the container and its anonymous volumes, and deletes `session.json`.

## Verification (`tld check`)

1. The validator runs inside the lab container, whether `tld check` is typed in the lab shell or on the host.
2. Exit status `0` is a pass (`[ok] PASSED`); anything else is a failure (`[fail] FAILED`), and nothing is submitted.
3. On a pass, the CLI signs the result (HMAC-SHA256) with the device key and submits it to `POST /results`.
4. If the API cannot be reached, the signed result is queued and sent on the next `tld sync`.

XP goes to the learner's memberships in workspaces that use the lab. See [Backend](/docs/architecture/backend) for the server-side checks.