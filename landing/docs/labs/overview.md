---
title: "Labs Overview"
description: "How hands-on labs are structured, categorized, and evaluated."
section: "Labs"
---

TLD labs are hands-on troubleshooting and configuration scenarios that run locally in isolated Docker containers on your machine.

## Structure

Curriculum content follows a four-tier taxonomy:

```text
Track (Linux, Git, Docker, Nginx, Kubernetes, Terraform)
  └── Module (e.g., linux-fundamentals, docker-containers)
        └── Section (e.g., 02-terminal-basics, 03-filesystem-overview)
              └── Lab Challenge (e.g., lnx-open-terminal)
```

## Difficulty Tiers

Labs are categorized across five difficulty tiers (shown as badges in the `tld` TUI and web dashboard):

* **Foundational (5–10 min):** First-step orientation labs covering terminal basics, core commands, and essential concepts.
* **Beginner (10–15 min):** Single-concept troubleshooting and configuration tasks (filesystem layout, container lifecycle, basic Git workflows, ConfigMaps).
* **Intermediate (15–30 min):** Multi-step configuration and debugging scenarios (reverse proxies, custom Docker bridge networks, Kubernetes `CrashLoopBackOff` triage).
* **Advanced (30–45 min):** Production incident response, multi-service troubleshooting, and infrastructure state drift detection.
* **Expert (45–60+ min):** Deep-dive mastery challenges involving kernel/runtime internals, security hardening, and complex multi-component recovery with minimal guidance.

## How Labs Run and Validate

Every lab runs inside a disposable local container provisioned by the TLD CLI using an environment profile tailored to the scenario:

* **`tld-ubuntu`** (default): Clean Ubuntu sandbox with `systemd`, `sudo`, `curl`, and `python3` for Linux, Git, Nginx, and Terraform labs.
* **`tld-dind`**: Docker-in-Docker sandbox for container and networking labs that require a running Docker daemon.
* **`tld-kind`**: Kubernetes-in-Docker sandbox for labs that require a live local cluster.

### Standard Learner Workflow

1. **Sync curriculum:** Run `tld sync --all` (or browse interactively with `tld`) to download modules and labs for your active workspace.
2. **Start a lab:** Run `tld start <lab-id>` to provision the container, initialize the broken or target state, and open an interactive shell. Use `tld attach` if you exit the shell and need to re-enter.
3. **Validate with `tld check`:** Run `tld check` from your host terminal to execute the lab's `validator.sh` script inside the active container. The CLI prints `[ok]` and `[fail]` checks for each requirement.
4. **Earn XP:** When all checks pass (`[ok] PASSED`), the CLI signs the completion payload with `~/.tld/device.key` and submits it to credit XP in your active workspace.
5. **Clean up:** Run `tld stop` to destroy the lab container and reset active lab state.

For a full step-by-step example, see the [First Lab Walkthrough](/docs/getting-started/first-lab), [Learning Paths](/docs/labs/learning-paths), or [Lab Engine Architecture](/docs/architecture/lab-engine).