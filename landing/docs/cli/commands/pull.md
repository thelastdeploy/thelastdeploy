---
title: "tld pull"
description: "Pull an official verified curriculum module into a local directory for customization."
section: "CLI"
---

`tld pull` exports an official verified TLD curriculum module into `./<module-id>/` and records baseline hashes in `.tld-baseline.json` so subsequent `tld publish` runs only fork modified sections or labs.

## Usage

```bash
tld pull <module-id>
```

## Permissions & Availability

- Must be run from the host machine (not inside a lab container).
- Requires authentication (`tld login`) and **`content.publish`** permission in the active workspace.
- **Not available in platform workspaces** (`org_type == "platform"`). `tld pull` is hidden from `tld help` when the active workspace is a platform org and rejected if invoked directly.

