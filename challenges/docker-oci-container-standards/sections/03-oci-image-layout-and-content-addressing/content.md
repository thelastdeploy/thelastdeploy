# OCI Image Layout and Content Addressing

An **OCI Image Layout** is a standardized directory/archive format for storing OCI images on disk using **content-addressed storage**:

```text
oci-image-dir/
├── oci-layout          # JSON marker: {"imageLayoutVersion": "1.0.0"}
├── index.json          # Entrypoint OCI Image Index listing top-level descriptors
└── blobs/
    └── sha256/
        ├── <64-hex>    # Every manifest, config, and layer stored by its exact SHA-256 hash
        └── ...
```

---

## Content-Addressed Integrity

Because every file in `blobs/sha256/<hash>` is named after the SHA-256 digest of its own contents:

1. Identical layers across different images are **automatically deduplicated** to a single blob file.
2. Integrity verification is built in: running `sha256sum blobs/sha256/<hash>` must match `<hash>` byte-for-byte.

---

## Lab Tasks

### Task 1: Explore OCI Image Layout Directory (`dkr-explore-oci-image-layout-directory`)

1. Start the lab:
   ```bash
   tld start dkr-explore-oci-image-layout-directory
   ```
2. Inspect `$HOME/oci-labs/layout-dir/bundle`, verify `oci-layout`, `index.json`, and `blobs/sha256`, and count the total number of blobs into `blob-count.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect OCI Layout Metadata (`dkr-inspect-oci-layout-metadata`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-oci-layout-metadata
   ```
2. Extract `imageLayoutVersion` from `oci-layout` and the top-level `manifests[0].mediaType` and `manifests[0].digest` from `index.json` into `$HOME/oci-labs/layout-meta/meta.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Verify OCI Content Digests (`dkr-verify-oci-content-digests`)

1. Start the lab:
   ```bash
   tld start dkr-verify-oci-content-digests
   ```
2. Verify every file in `$HOME/oci-labs/verify-digests/bundle/blobs/sha256/` with `sha256sum` against its filename, identifying any corrupted blob (if present) or recording `all_valid=true` / `corrupted=<filename>` in `digest-check.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Export Container Image to OCI Layout (`dkr-export-container-image-to-oci-layout`)

1. Start the lab:
   ```bash
   tld start dkr-export-container-image-to-oci-layout
   ```
2. Build `$HOME/oci-labs/export-oci/Dockerfile` into an OCI layout archive and unpack it into `$HOME/oci-labs/export-oci/oci-out`.
3. Validate your solution:
   ```bash
   tld check
   ```

