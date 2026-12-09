---
title: "tld publish"
description: "Publish a local curriculum module directory to the active workspace."
section: "CLI"
---

`tld publish` parses a local module directory, computes SHA-256 content hashes, detects unmodified inherited TLD sections/labs via `.tld-baseline.json`, and uploads the module to the active workspace.

## Usage

```bash
tld publish <folder-path>
```

## Permissions & Requirements

- Must be run from the host machine (not inside a lab container).
- Requires authentication (`tld login`) and the **`content.publish`** permission in the active workspace.
- Available in both organization workspaces and the platform workspace (`tld`) when the user holds `content.publish`.
- Running `tld publish` without arguments still checks authentication and `content.publish` permission first before printing usage instructions.

