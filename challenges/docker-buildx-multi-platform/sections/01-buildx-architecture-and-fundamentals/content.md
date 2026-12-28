# Buildx Architecture and Fundamentals

Modern infrastructure mixes CPU architectures: developer laptops on Apple Silicon (`linux/arm64`), cloud servers on x86_64 (`linux/amd64`) or AWS Graviton (`linux/arm64`), and edge devices (`linux/arm/v7`). Shipping separate tags like `myapp:1.0-amd64` and `myapp:1.0-arm64` forces users to manually pick tags.

**Docker Buildx** solves this by orchestrating **BuildKit** to build multiple architectures in a single command and publish them under one unified tag backed by an **OCI Image Index** (manifest list).

---

## Buildx vs. BuildKit

| Component | Role |
| :--- | :--- |
| **BuildKit** | The low-level build engine (LLB solver, workers, cache, secrets, exporters) |
| **Buildx (`docker buildx`)** | The Docker CLI plugin and orchestration layer managing builders, drivers, multi-node/multi-platform builds, and `bake` |

When you run `docker buildx build --platform linux/amd64,linux/arm64 ...`:

1. Buildx sends the build definition to the active **builder instance**.
2. BuildKit evaluates the build graph **once per target platform** (reusing shared platform-independent steps where possible).
3. An exporter packages all platform variants together into an **OCI Image Index** (for registries with `--push`, or an OCI tarball with `--output type=oci,dest=...`).

---

## Why `--load` Cannot Export Multi-Platform Images

A classic Docker Engine image store (without the containerd image store enabled) can only hold **one** platform manifest per image tag. Therefore:

- **Single-platform build:** `--load` loads the image directly into `docker images`.
- **Multi-platform build:** Use `--push` (to a registry) or `--output type=oci,dest=./bundle.tar` (to an OCI archive).

