# OCI Interoperability and Conformance

Standardizing image manifests and runtime bundles allows images and containers to move between Docker, containerd, Podman, Buildah, and Kubernetes CRI runtimes without vendor lock-in.

---

## Docker MediaTypes vs. OCI MediaTypes

| Artifact | Docker Schema 2 MediaType | OCI MediaType |
| :--- | :--- | :--- |
| **Image Index** | `application/vnd.docker.distribution.manifest.list.v2+json` | `application/vnd.oci.image.index.v1+json` |
| **Image Manifest** | `application/vnd.docker.distribution.manifest.v2+json` | `application/vnd.oci.image.manifest.v1+json` |
| **Image Config** | `application/vnd.docker.container.image.v1+json` | `application/vnd.oci.image.config.v1+json` |
| **Layer Blob** | `application/vnd.docker.image.rootfs.diff.tar.gzip` | `application/vnd.oci.image.layer.v1.tar+gzip` |

Modern BuildKit and registries support both seamlessly, with OCI mediaTypes now the default for multi-platform images and attestations.

---

## Lab Tasks

### Task 1: Compare OCI Image Implementations (`dkr-compare-oci-image-implementations`)

1. Start the lab:
   ```bash
   tld start dkr-compare-oci-image-implementations
   ```
2. Compare the Docker-exported (`docker save`) `manifest.json` against the OCI-exported (`--output type=oci`) `index.json` + `oci-layout` in `$HOME/oci-labs/cmp-impl`, recording the structural differences in `comparison.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Validate OCI Image Layout Compatibility (`dkr-validate-oci-image-layout-compatibility`)

1. Start the lab:
   ```bash
   tld start dkr-validate-oci-image-layout-compatibility
   ```
2. Write a layout conformance script `$HOME/oci-labs/layout-compat/check-layout.sh` verifying `oci-layout` (`imageLayoutVersion == "1.0.0"`), `index.json` (`schemaVersion == 2`), and `blobs/sha256` existence, and test it on `valid-oci` and `invalid-oci`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate OCI Runtime Compatibility (`dkr-investigate-oci-runtime-compatibility`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-oci-runtime-compatibility
   ```
2. Inspect `runc --version` (`runc` spec version) and `docker info --format '{{.DefaultRuntime}}'` to record the host's OCI runtime compatibility summary in `$HOME/oci-labs/rt-compat/compat.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

