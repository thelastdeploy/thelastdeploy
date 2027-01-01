---
title: "CI/CD Concepts & Pipelines"
description: "Pipeline architecture, automated testing stages, artifact management, and delivery strategies."
section: "Learn"
---

## CI vs CD: Definitions

* **Continuous Integration (CI):** Developers merge code changes into shared repositories frequently. Every commit triggers automated build scripts, unit tests, and code style linters to verify integration stability.
* **Continuous Delivery (CD):** Automated deployment pipeline that ensures code changes pass integration testing and are automatically staged for production release.
* **Continuous Deployment (CD):** Automatic deployment of verified commits directly to production without manual gatekeeping.

---

## Pipeline Execution Lifecycle

```mermaid
graph LR
    SRC["Source<br/><i>(git push)</i>"] --> BUILD["Build<br/><i>(docker build)</i>"]
    BUILD --> TEST["Test<br/><i>(pytest / go test)</i>"]
    TEST --> SEC["Security<br/><i>(trivy / snyk)</i>"]
    SEC --> DEPLOY["Deploy<br/><i>(k8s / ssh)</i>"]
```

### Stage Breakdown

1. **Source / Trigger:** Webhook fires on `git push` or pull request creation.
2. **Build:** Compiles binary artifacts or builds OCI Docker images (`docker build`).
3. **Test:** Executes unit test suites, integration tests, and database migrations in disposable test containers.
4. **Security & Linting:** Scans container image layers for known CVEs (`trivy image`), checks code style (`golangci-lint`, `ruff`).
5. **Publish & Deploy:** Pushes container image to remote registry (`docker push`) and updates target cluster deployment.

---

## Key Pipeline Strategies

* **Fail-Fast:** Place fast-executing linters and unit tests at the start of the pipeline so invalid commits fail in seconds.
* **Hermetic Build Environments:** Build and test artifacts inside isolated Docker containers rather than relying on shared runner host dependencies.
* **Immutable Artifacts:** Build a container image once during the build stage and promote that exact image digest through testing, staging, and production environments.

---

## Practice in TLD

> **Coming Soon:** A dedicated **CI/CD Pipelines (Jenkins)** track is currently in development. Follow progress on the [Upcoming Labs & Roadmap](/docs/labs/upcoming) page.

In the meantime, learners can build the core skills every CI/CD pipeline depends on across TLD's live **Git**, **Docker**, and **Kubernetes** tracks:

* **Source Control (Git):** Practice staging and committing cleanly with `git-commit-changes`.
* **Container Builds (Docker):** Repair broken image builds with `dkr-fix-broken-dockerfile`.
* **Cluster Delivery (Kubernetes):** Manage configuration and debug failing rollouts with `k8s-create-configmap` and `k8s-debug-crashloopbackoff`.

```bash
tld login
tld sync --all
tld list git
tld start git-commit-changes
tld attach    # Re-enter the container shell if needed
tld check     # Validate your solution
tld stop      # Tear down the lab container
```

You can also run `tld` with no arguments to launch the interactive TUI, or browse all active tracks in [Learning Paths](/docs/labs/learning-paths).