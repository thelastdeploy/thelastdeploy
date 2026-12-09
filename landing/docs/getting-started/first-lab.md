---
title: "First Lab Walkthrough"
description: "Step-by-step walkthrough of starting, troubleshooting, and validating a lab."
section: "Getting Started"
---

This walkthrough demonstrates how to complete a lab challenge using `tld start`, standard terminal commands, `tld check`, and `tld stop`.

## 1. Start the Lab Environment

You can browse and launch any synced lab from the interactive TUI (`tld`), or start it directly by ID:

```bash
tld start lnx-file-permissions
```

The CLI provisions an isolated Docker container for the scenario, prints the scenario prompt, and opens an interactive shell inside the container.

## 2. Inspect and Fix Inside the Container

Inside the container shell, inspect the target file:

```bash
ls -la /workspace/deploy.sh
```

Output:

```text
-rw-r--r-- 1 root root 84 Oct 6 12:00 /workspace/deploy.sh
```

Attempting to run `/workspace/deploy.sh` returns a permission denied error because the executable bit (`x`) is missing. Add executable permissions:

```bash
chmod +x /workspace/deploy.sh
```

If you exit the container shell and need to return to it later, run `tld attach`.

## 3. Run `tld check`

From your host terminal, validate your fix by running `tld check`:

```bash
tld check
```

Output:

```text
Running validator for lnx-file-permissions...
  [ok] CHECK_FILE_EXISTS: deploy.sh is present.
  [ok] CHECK_EXEC_PERM: deploy.sh has executable mode (+x).
  [ok] CHECK_EXECUTION: deploy.sh executed with status 0.

[ok] PASSED
```

`tld check` executes `validator.sh` inside the active lab container. When all assertions pass, the CLI signs the result with `~/.tld/device.key` and submits it to `POST /results` to award XP in your active workspace.

## 4. Stop the Lab

Clean up the lab container and reset active lab state:

```bash
tld stop
```
