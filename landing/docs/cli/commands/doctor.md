---
title: "tld doctor"
description: "Diagnose local system requirements, TLD setup, and API connectivity."
section: "CLI"
---

`tld doctor` runs automated diagnostic checks to verify that your system is configured correctly to run TLD lab containers. You can also view this inside the interactive TUI (`[d] System Doctor`).

## Usage

```bash
tld doctor
```

## Diagnostics Performed

1. **System Requirements:** Checks `Docker` daemon status, `bash`, `python3`, `kind`, and `kubectl`.
2. **TLD Setup:** Verifies `~/.tld/config.yaml`, locally synced modules/labs for the active workspace, and authentication state.
3. **Connectivity:** Verifies reachability of the TLD API and GitHub (used by `tld update`).

## Example Output

```text
TLD Doctor  Checking system readiness for TLD labs

System Requirements
  [ok]    Docker       running (v29.9.1)
  [ok]    bash         /usr/bin/bash
  [ok]    python3      /usr/bin/python3 (3.12.3)
  [warn]  kind         not installed
          -> Needed for Kubernetes labs (https://kind.sigs.k8s.io)
  [warn]  kubectl      not installed
          -> Needed for Kubernetes labs (https://kubernetes.io/docs/tasks/tools/)

TLD Setup
  [ok]    Config file  /home/user/.tld/config.yaml
  [ok]    Labs synced  66 modules, 669 labs
  [ok]    Auth         logged in

Connectivity
  [ok]    TLD API      reachable (https://api.thelastdeploy.com)
  [ok]    GitHub       reachable
```
