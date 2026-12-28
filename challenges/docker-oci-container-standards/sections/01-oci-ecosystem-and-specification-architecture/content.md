# OCI Ecosystem and Specification Architecture

Before the **Open Container Initiative (OCI)** was formed in 2015 under the Linux Foundation, container image formats and runtime behavior were tightly coupled to Docker. The OCI standardized those interfaces so images built by one tool (Docker, BuildKit, Podman, Kaniko) can be stored in any registry and executed by any compliant runtime (`runc`, `crun`, `containerd`, `CRI-O`).

---

## The Three OCI Specifications

| Specification | What It Standardizes | Primary Artifacts |
| :--- | :--- | :--- |
| **OCI Image Spec (`image-spec`)** | Image manifests, indexes, config JSON, filesystem layers, and OCI Image Layout | `index.json`, `oci-layout`, `blobs/sha256/...` |
| **OCI Runtime Spec (`runtime-spec`)** | Execution bundle, lifecycle operations (`create`, `start`, `state`, `kill`, `delete`), and hooks | `config.json` + `rootfs/` |
| **OCI Distribution Spec (`distribution-spec`)** | HTTP REST API for pushing/pulling manifests, blobs, and tags | `/v2/<name>/manifests/<ref>`, `/v2/<name>/blobs/<digest>` |

---

## How Image Spec Meets Runtime Spec

1. A container engine pulls an **OCI Image** (Image Index -> Image Manifest -> Config JSON + Layer tarballs).
2. It unpacks the layers into a merged `rootfs/` and translates the Image Config (`Cmd`, `Entrypoint`, `Env`, `User`, `WorkingDir`) plus host overrides into an **OCI Runtime `config.json`**.
3. An OCI Runtime (`runc`, `crun`) reads `config.json` and `rootfs/` and creates the container.

