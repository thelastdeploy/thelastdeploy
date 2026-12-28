# Multi-Platform Manifests and Image Indexes

When you push a single-platform image, the tag points directly to an **Image Manifest** (describing one config + one set of layers). When you push a multi-platform image, the tag points to an **OCI Image Index** (or Docker **Manifest List**)—a top-level JSON document that maps `(os, architecture)` pairs to individual platform-specific image manifests.

---

## OCI Image Index vs. Platform Image Manifest

| Artifact | Media Type | Contents |
| :--- | :--- | :--- |
| **OCI Image Index** | `application/vnd.oci.image.index.v1+json` | List of `manifests[]` entries, each with `digest` and `platform` (`os`, `architecture`) |
| **Platform Image Manifest** | `application/vnd.oci.image.manifest.v1+json` | `config` digest and `layers[]` digests for one specific architecture |

---

## Inspecting Multi-Platform Manifests

Use `docker buildx imagetools inspect` to inspect both the index and its per-platform manifests in a registry:

```bash
# Inspect the multi-platform index and all platform entries
docker buildx imagetools inspect localhost:5000/myapp:1.0

# Inspect raw JSON of the index/manifest
docker buildx imagetools inspect --raw localhost:5000/myapp:1.0
```

When a client runs `docker pull localhost:5000/myapp:1.0`, the container runtime reads the OCI Image Index, matches the host's `os/architecture` (or `--platform` override), and downloads only that platform's manifest and layers.

---

## Lab Tasks

### Task 1: Inspect Multi-Platform Image Manifest (`dkr-inspect-multi-platform-image-manifest`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-multi-platform-image-manifest
   ```
2. Inspect `localhost:5000/mp-inspect:1.0` using `docker buildx imagetools inspect` and save the output to `$HOME/bx-labs/manifests/manifest-inspect.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Verify OCI Image Index Platform Entries (`dkr-verify-oci-image-index-platform-entries`)

1. Start the lab:
   ```bash
   tld start dkr-verify-oci-image-index-platform-entries
   ```
2. Inspect the raw OCI Image Index JSON of `localhost:5000/mp-index:1.0` (`--raw`) and record the `mediaType` and platform architectures into `$HOME/bx-labs/index-verify/index-summary.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Platform Image Selection (`dkr-investigate-platform-image-selection`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-platform-image-selection
   ```
2. Pull `localhost:5000/mp-select:1.0` explicitly for `linux/arm64` and `linux/amd64` (or inspect their distinct digests) and record both platform digests in `$HOME/bx-labs/plat-select/digests.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

