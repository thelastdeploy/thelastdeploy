# BuildKit Architecture and Fundamentals

Traditional Docker image builds processed each `Dockerfile` instruction sequentially, one layer at a time, sending the entire build context to the daemon before starting. **BuildKit** is Docker's modern build engine designed from the ground up for speed, concurrency, security, and extensibility.

---

## Legacy Builder vs. BuildKit

| Capability | Legacy Builder | BuildKit |
| :--- | :--- | :--- |
| **Execution model** | Sequential, line-by-line | Directed Acyclic Graph (DAG) with parallel execution |
| **Build context transfer** | Sends entire context upfront | Streams only files actually needed by `COPY`/`ADD` |
| **Unused stages** | Executes all stages | Skips unreachable stages automatically |
| **Cache management** | Local layer cache only | Local, inline, registry, GHA/S3 cache backends |
| **Secrets & SSH** | Risk of leaking into image layers | Ephemeral `--mount=type=secret` and `--mount=type=ssh` |
| **Frontend syntax** | Fixed inside `dockerd` | Pluggable frontends via `# syntax=...` directive |

---

## Core BuildKit Components

BuildKit separates **what** to build from **how** it is executed:

1. **Frontend:** Translates a build definition (such as a `Dockerfile`) into **LLB** (Low-Level Build), a binary intermediate representation of the dependency graph.
2. **LLB Solver:** Analyzes the DAG, determines which vertices can execute in parallel, checks content-addressable cache keys, and skips unused branches.
3. **Workers (`runc` / `containerd`):** Execute individual build steps in isolated sandboxes, mount secrets or caches ephemerally, and produce OCI/Docker image layers.
4. **Exporters:** Package the resulting filesystem graph into a local Docker image (`docker`), an OCI tarball (`oci`), a local directory (`local`), or a remote registry (`image`).

---

## How DAG Execution Improves Speed

Because LLB models dependencies explicitly:

- Independent `RUN` or `COPY` steps that do not depend on each other's output can run **concurrently**.
- If a `Dockerfile` defines multiple targets (e.g., `dev`, `test`, `prod`), BuildKit only builds the vertices reachable from the requested `--target`.
- Content-based checksums on `COPY` inputs mean touching an unrelated file in the build context no longer invalidates downstream steps.

> [!NOTE]
> BuildKit is the default builder in modern Docker Engine releases (`docker build` delegates to `docker buildx build`). In older setups or scripts, `DOCKER_BUILDKIT=1` explicitly enables BuildKit.

