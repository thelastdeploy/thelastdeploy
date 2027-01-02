---
title: "DevOps Fundamentals"
description: "Core practices: system automation, feedback loops, containerization, and infrastructure as code."
section: "Learn"
---

## What DevOps Solves in Practice

In traditional infrastructure models, software development and operational management operate as isolated functions. Developers build features in local environments, while operations engineers manage production deployment and incident response. This separation introduces friction when code behaves differently in production than it did on developer hardware.

DevOps addresses this gap by standardizing environments, automating deployment pipelines, and integrating monitoring into application lifecycles.

```mermaid
graph LR
    PLAN[PLAN] --> CODE[CODE]
    CODE --> BUILD[BUILD]
    BUILD --> TEST[TEST]
    TEST --> RELEASE[RELEASE]
    RELEASE --> DEPLOY[DEPLOY]
    DEPLOY --> OPERATE[OPERATE]
    OPERATE --> MONITOR[MONITOR]
    MONITOR --> PLAN
```

---

## Core Operational Pillars

### 1. Continuous Integration & Delivery (CI/CD)
Automated testing and build systems validate code on every commit. This ensures main branches remain in a deployable state and regressions are caught before reaching servers.

### 2. Infrastructure as Code (IaC)
Infrastructure state—such as cloud virtual networks, firewall rules, and compute instances—is declared using configuration files (Terraform, CloudFormation, Ansible) stored in version control alongside application source code.

### 3. Containerization
Packaging application code with its runtime dependencies, configuration files, and system binaries into OCI image specifications eliminates environment mismatches between developer machines, CI test runners, and production hosts.

### 4. Observability & Telemetry
Collecting structured logs (`journalctl`, JSON log streams), system metrics (Prometheus scrapers), and distributed traces gives operators visibility into memory leaks, high latency, and service dependencies.

---

## Practice in TLD

TLD lets learners practice real failure modes across six active tracks — **Linux, Git, Docker, Nginx, Kubernetes, and Terraform**:

* **Linux & Nginx:** Navigating filesystems, triaging production servers, and repairing reverse proxy routing (`lnx-open-terminal`, `lnx-triage-production-server`, `nginx-fix-reverse-proxy`).
* **Git & Docker:** Managing clean repository history, fixing broken `Dockerfile` builds, and configuring custom bridge networks (`git-commit-changes`, `dkr-fix-broken-dockerfile`, `dkr-create-bridge-network`).
* **Kubernetes & Terraform:** Creating `ConfigMap` resources, debugging `CrashLoopBackOff` Pods, and detecting infrastructure state drift (`k8s-create-configmap`, `k8s-debug-crashloopbackoff`, `tf-detect-drift`).

Dedicated **CI/CD Pipelines** and **Observability & Monitoring** tracks are [coming soon](/docs/labs/upcoming).

```bash
# Authenticate, sync curriculum, and browse or launch labs
tld login
tld sync --all
tld list

# Or launch the interactive TUI with no arguments
tld
```

Explore all active tracks in [Learning Paths](/docs/labs/learning-paths) or start with the [Beginner Labs Catalog](/docs/labs/beginner).