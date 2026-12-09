---
title: "tld update"
description: "Check for and install CLI binary updates."
section: "CLI"
---

`tld update` checks GitHub Releases for newer versions of the CLI agent and replaces the installed binary.

## Usage

```bash
tld update [flags]
```

## Flags

* `--check`: Check if an update is available without replacing the binary.
* `--edge` / `--latest`: Update to the latest bleeding-edge pre-release build instead of the latest stable release.
* `--force`: Re-download and replace the binary even if the installed version matches.
* `--version <tag>`: Install a specific release tag (for example, `v2.0.0`).
* `-h, --help`: Display command usage help.
