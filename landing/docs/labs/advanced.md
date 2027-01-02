---
title: "Advanced Labs Catalog"
description: "Advanced and Expert challenges covering production incident triage, state drift, and deep system mastery."
section: "Labs"
---

## Advanced Challenges

Advanced labs simulate realistic operational incidents and infrastructure state issues that require systematic investigation:

* **Triage a Production Linux Server (`lnx-triage-production-server`):** Run emergency triage diagnostics (`uptime`, `df -h`, `free -m`) to assess system load, disk utilization, and memory pressure during an incident. *(Track: Linux · Module: `production-linux-troubleshooting`)*
* **Detect Infrastructure State Drift (`tf-detect-drift`):** Inspect out-of-band infrastructure modifications using `terraform plan` to identify drift between declared configuration and live state. *(Track: Terraform · Module: `terraform-state`)*

## Expert Tier

Beyond Advanced scenarios, TLD includes an **Expert** difficulty tier (`[expert]` badge in the `tld` TUI) built for experienced practitioners. Expert challenges provide minimal hand-holding and combine multiple failure domains, including:

* **Linux Mastery & Incident Response** (e.g., `linux-mastery-challenges`, `linux-incident-response`, `linux-performance-engineering`)
* **Container Security & Runtime Internals** (e.g., `docker-container-hardening`, `docker-runtime-internals`)

## Running an Advanced or Expert Lab

```bash
tld sync --all
tld start lnx-triage-production-server
```

Use `tld attach` to return to the active container shell, `tld check` to validate your solution, and `tld stop` when finished. You can also browse all synced tiers interactively by running `tld`.