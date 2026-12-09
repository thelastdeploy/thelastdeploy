---
title: "CLI Usage Examples"
description: "Common workflows for learners, workspace members, and curriculum authors."
section: "CLI"
---

## Interactive Workflow (Recommended)

```bash
# Open the interactive TUI (Home Menu, Browse Labs, Search, Sync, Workspace, Doctor)
tld
```

## Learner CLI Workflow

```bash
# 1. Authenticate and verify system readiness
tld login
tld doctor

# 2. Sync curriculum for your active workspace and browse tracks
tld sync
tld list
tld list docker

# 3. Start a lab, solve it, validate, and clean up
tld start dkr-run-hello
tld check
tld stop
```

## Organization Workspace & Authoring Workflow

```bash
# List and switch to an organization workspace
tld workspace
tld workspace switch apex-univ

# Sync org-specific curriculum
tld sync

# Pull an official module, customize locally, and publish (requires content.publish)
tld pull docker-fundamentals
tld publish ./docker-fundamentals
```
