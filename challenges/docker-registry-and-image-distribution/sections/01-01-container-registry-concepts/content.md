## Container Registry Concepts

A **container registry** is a storage and distribution server for Docker images. Instead of copying tarballs between machines, teams push built images to a registry and pull them onto test or production hosts.

---

## 1. Public vs. Private Registries

- **Docker Hub (`docker.io`)**: The default public registry when no registry host is specified in an image name (e.g., `alpine:3.18.5` resolves to `docker.io/library/alpine:3.18.5`).
- **Cloud & Self-Hosted Registries**: Amazon ECR, Google Artifact Registry, GitHub Container Registry (`ghcr.io`), Harbor, or a self-hosted Docker Registry (`registry:2` on `localhost:5000`).

---

## 2. How Registries Store Images

Registries store two kinds of objects under the OCI Distribution / Registry v2 API:

1. **Layer Blobs**: Compressed filesystem layers, addressed by their `sha256` digest and deduplicated across images.
2. **Manifests**: JSON documents that map a tag (like `1.0`) to a list of layer digests and the image config digest.

Because layers are deduplicated by digest, pushing an updated image only uploads the layers that actually changed.

