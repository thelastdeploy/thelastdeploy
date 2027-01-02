---
title: "Beginner Labs Catalog"
description: "Foundational and beginner hands-on labs for Linux, Docker, Git, and Kubernetes."
section: "Labs"
---

## Beginner Challenges

These verified labs are ideal starting points for learners building core terminal, container, version-control, and Kubernetes skills:

* **Open Your First Linux Terminal (`lnx-open-terminal`):** Get oriented in a Linux shell using `whoami`, `pwd`, and `ls` inside a local sandbox. *(Track: Linux · Module: `linux-fundamentals`)*
* **Identify Standard System Directories (`lnx-identify-directories`):** Explore the Linux root filesystem (`/`) and locate standard system directories such as `/etc`. *(Track: Linux · Module: `linux-fundamentals`)*
* **Start a Stopped Container (`dkr-start-stopped-container`):** Inspect and restart a stopped Docker container (`stopped-sleeper`) and verify its running state. *(Track: Docker · Module: `docker-fundamentals`)*
* **Fix a Broken Dockerfile (`dkr-fix-broken-dockerfile`):** Diagnose and repair syntax and instruction errors in a `Dockerfile`, then verify the image builds cleanly. *(Track: Docker · Module: `docker-images`)*
* **Commit Staged Changes (`git-commit-changes`):** Stage files, create a clean Git commit, and verify repository status. *(Track: Git · Module: `git-fundamentals`)*
* **Create a Kubernetes ConfigMap (`k8s-create-configmap`):** Create and inspect a `ConfigMap` (`app-config`) in a local Kubernetes cluster using `kubectl`. *(Track: Kubernetes · Module: `k8s-configuration-storage`)*

## Running a Beginner Lab

Sync your curriculum and start any lab by ID (or launch the interactive `tld` TUI):

```bash
tld sync --all
tld start lnx-open-terminal
```

After completing the task inside the container shell, validate your work and clean up from your host terminal:

```bash
tld check
tld stop
```

Ready for multi-step troubleshooting? Continue to the [Intermediate Labs Catalog](/docs/labs/intermediate).