---
title: "tld logout"
description: "Remove saved authentication credentials and unpair CLI device."
section: "CLI"
---

`tld logout` removes saved user tokens, device keys, and active workspace metadata from `~/.tld/config.yaml` and `~/.tld/device.key`. You can also trigger logout from the interactive TUI (`[o] Logout`).

## Usage

```bash
tld logout
```

## Behavior

* Clears `auth_token`, `username`, `active_org`, and `active_org_type` in `~/.tld/config.yaml`.
* Removes `~/.tld/device.key`.
* Does not delete locally synced workspace bundles under `~/.tld/workspaces/` or Docker container images.

## Example

```bash
tld logout
# Output: Logged out. Cleared local credentials from ~/.tld/config.yaml
```
