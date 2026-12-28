# OCI Image Specification

The **OCI Image Specification** defines a content-addressed graph of JSON documents and compressed filesystem tarballs:

```text
[ OCI Image Index ] (application/vnd.oci.image.index.v1+json)
        |  (manifests[] -> descriptor)
        v
[ OCI Image Manifest ] (application/vnd.oci.image.manifest.v1+json)
        |---- config descriptor ---> [ Image Config JSON ] (architecture, os, config, rootfs.diff_ids)
        +---- layers[] descriptors -> [ Layer Tarballs ] (.tar.gz / .tar+zstd)
```

---

## Key OCI Descriptors and Objects

Every reference in an OCI image is a **Descriptor** containing three core fields:

- `mediaType`: Identifies the schema of the referenced blob.
- `digest`: `sha256:<hex>` of the exact compressed blob bytes.
- `size`: Exact byte length of the blob.

Inside the **Image Config JSON**:

- `architecture` & `os`: Target platform (e.g., `amd64`, `linux`).
- `config`: Runtime defaults (`Env`, `Cmd`, `Entrypoint`, `WorkingDir`, `User`).
- `rootfs.diff_ids`: Uncompressed SHA-256 digests of each layer tarball (in order from base to top).

---

## Lab Tasks

### Task 1: Inspect OCI Image Manifest (`dkr-inspect-oci-image-manifest`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-oci-image-manifest
   ```
2. Inspect the OCI Image Manifest JSON inside `$HOME/oci-labs/manifest/bundle` and record its `mediaType`, `config.digest`, and layer count in `manifest-summary.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Examine OCI Image Config Object (`dkr-examine-oci-image-config-object`)

1. Start the lab:
   ```bash
   tld start dkr-examine-oci-image-config-object
   ```
2. Locate the Image Config blob referenced by `manifest.json` in `$HOME/oci-labs/config-obj/bundle` and extract `architecture`, `os`, and `rootfs.diff_ids | length` into `config-summary.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Inspect OCI Image Index (`dkr-inspect-oci-image-index`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-oci-image-index
   ```
2. Inspect `$HOME/oci-labs/index/bundle/index.json` and the referenced OCI Image Index blob to list all `platform.os/platform.architecture` entries into `platforms.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Trace OCI Image Layer Descriptors (`dkr-trace-oci-image-layer-descriptors`)

1. Start the lab:
   ```bash
   tld start dkr-trace-oci-image-layer-descriptors
   ```
2. Trace every layer descriptor in the OCI Image Manifest at `$HOME/oci-labs/layers/bundle` (`mediaType`, `digest`, `size`) into `layers.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

