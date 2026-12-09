---
title: "CLI Configuration & Environment Variables"
description: "~/.tld/config.yaml schema, workspace cache layout, and environment variable overrides."
section: "CLI"
---

The CLI agent stores configuration in `~/.tld/config.yaml` (or `~/.tld-dev/config.yaml` for `tld-dev`) and device signing keys in `~/.tld/device.key`.

## File Schema (`~/.tld/config.yaml`)

```yaml
# The Last Deploy — agent configuration
environment: production
api_base_url: https://api.thelastdeploy.com
device_key_path: /home/user/.tld/device.key
challenges_dir: /home/user/.tld/challenges
auth_token: eyJhbGciOiJIUzI1Ni...
username: sarah_apex
active_org: apex-univ
active_org_type: org
```

## Keys

| Key | Default | Description |
| :--- | :--- | :--- |
| `environment` | `production` | Build/runtime mode (`production` or `local`). |
| `api_base_url` | `https://api.thelastdeploy.com` | Base URL of the TLD backend API (`http://localhost:9001` in `local`). |
| `device_key_path` | `~/.tld/device.key` | Path to the HMAC signing key used by `tld check`. |
| `challenges_dir` | `~/.tld/challenges` | Legacy fallback directory (active workspaces use `~/.tld/workspaces/<org-slug>/challenges`). |
| `auth_token` | `""` | JWT access token issued during `tld login`. |
| `username` | `""` | Currently authenticated username. |
| `active_org` | `""` | Active workspace slug (defaults to `tld` when unset). |
| `active_org_type` | `""` | Cached organization type (`platform` or `org`) used for instant `tld help` rendering. |

## Environment Variables

Environment variables override values in `~/.tld/config.yaml`:

* `TLD_API_URL`: Override the backend API server URL.
* `TLD_ENV`: Set environment mode (`local` or `production`).
* `TLD_IN_CONTAINER`: Automatically set to `1` inside disposable lab containers.
* `TLD_NON_INTERACTIVE`: Set to `1` in automated test harnesses when calling `tld start`.
