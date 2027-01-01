---
title: "Learning Paths"
description: "All six active TLD tracks and how self-paced modules relate to organization learning paths and cohorts."
section: "Labs"
---

## Self-Paced Modules vs. Organization Learning Paths

The Last Deploy supports two ways for learners to progress through curriculum:

* **Self-Paced Modules:** The open catalog of tracks and modules available in the default platform workspace. Any learner can sync them locally (`tld sync --all`), inspect them with `tld list` or the interactive `tld` TUI, and work through labs in any order.
* **Organization Learning Paths & Cohorts:** Structured sequences of modules curated inside an organization workspace for teams, bootcamps, or instructor-led cohorts. Learners in an organization can switch context with `tld workspace switch <slug>` and sync their workspace's assigned modules.

## Active Tracks

### Linux Administration
* Linux Fundamentals (`linux-fundamentals`)
* Filesystem & Storage Administration (`linux-filesystem-storage`)
* Process Management & Systemd (`linux-processes-services`)
* Linux Networking (`linux-networking`)
* Production Linux Troubleshooting (`production-linux-troubleshooting`)

### Git & Version Control
* Git Fundamentals (`git-fundamentals`)
* Git Branching (`git-branching`)
* Remotes & Collaboration (`git-remotes-collaboration`)
* History & Recovery (`git-history-and-recovery`)
* Git Troubleshooting (`git-troubleshooting`)

### Docker & Container Engineering
* Docker Fundamentals (`docker-fundamentals`)
* Docker Images & Dockerfiles (`docker-images`)
* Working with Containers (`docker-containers`)
* Container Networking (`docker-networking`)
* Docker Compose (`docker-compose`)

### Nginx & Web Servers
* Nginx Fundamentals (`nginx-fundamentals`)
* Nginx Configuration (`nginx-configuration`)
* Reverse Proxy (`nginx-reverse-proxy`)
* Request Routing (`nginx-routing`)
* Security & Performance (`nginx-security-and-performance`)

### Kubernetes & Cloud Native
* Kubernetes Fundamentals (`k8s-fundamentals`)
* Pods (`k8s-pods`)
* Workloads (`k8s-workloads`)
* Services & Networking (`k8s-services-networking`)
* Configuration & Storage (`k8s-configuration-storage`)
* Kubernetes Troubleshooting (`k8s-troubleshooting`)

### Terraform & Infrastructure as Code
* Terraform Fundamentals (`terraform-fundamentals`)
* HCL Syntax (`terraform-hcl`)
* Resources (`terraform-resources`)
* State Management (`terraform-state`)
* Modules (`terraform-modules`)

## Browsing Synced Tracks

```bash
# Download all modules and labs for your active workspace
tld sync --all

# List all synced tracks, or drill into a specific track or module
tld list
tld list linux
tld list linux-fundamentals
```

Looking for CI/CD or Observability tracks? See [Upcoming Labs & Roadmap](/docs/labs/upcoming).