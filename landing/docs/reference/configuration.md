---
title: "Configuration Reference"
description: "Specification for CLI local config (~/.tld/config.yaml) and module/lab manifests."
section: "Reference"
---

## 1. CLI Local Configuration (`~/.tld/config.yaml`)

The TLD CLI reads and writes its configuration at `~/.tld/config.yaml` (or `~/.tld-dev/config.yaml` when `TLD_ENV=dev`).

```yaml
environment: prod
api_base_url: https://api.thelastdeploy.com
device_key_path: ~/.tld/device.key
challenges_dir: ~/.tld/workspaces/tld/challenges
auth_token: eyJhbGciOiJIUzI1Ni...
username: shreyansh
active_org: tld
active_org_type: platform
```

### Fields

* `environment` *(string)*: Target environment (`prod` or `dev`).
* `api_base_url` *(string)*: FastAPI backend base URL.
* `device_key_path` *(string)*: Path to the paired HMAC signing key (`~/.tld/device.key`, `0600` permissions).
* `challenges_dir` *(string)*: Active workspace curriculum directory (`~/.tld/workspaces/<active_org>/challenges`).
* `auth_token` *(string)*: JWT access token saved after `tld login`.
* `username` *(string)*: Authenticated username.
* `active_org` *(string)*: Active organization workspace slug (e.g., `tld` or `apex-univ`).
* `active_org_type` *(string)*: Active organization type (`platform` or `organization`).

---

## 2. Module & Lab Manifests (`module.json`, `lab.json`)

When authoring locally via `tld pull` / `tld publish`, each module directory contains `module.json` and each lab directory contains `lab.json`, `README.md`, and `validator.sh`:

```json
{
  "id": "dkr-fix-broken-container-network",
  "title": "Fix Broken Container Network",
  "difficulty": "intermediate",
  "xp": 50,
  "hints": [
    "Inspect the container's attached Docker networks with docker inspect."
  ]
}
```

### Key Lab Fields

* `id` *(string)*: Unique slug identifier for the lab within the owning organization (used with `tld start <id>`).
* `title` *(string)*: Display title in the web dashboard and CLI TUI.
* `xp` *(integer)*: XP awarded upon passing `tld check`.
* `hints` *(array of string)*: Optional progressive hints shown in the web UI.
