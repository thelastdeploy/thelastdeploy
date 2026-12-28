# containerd Images and Content Management

In `containerd`, an **image** is simply a named reference pointing to a manifest digest inside containerd's **content store**, while extracted layer filesystems live in **snapshotters** (typically `overlayfs`).

---

## Content Store and Unpacking

```bash
# List images in a namespace
ctr -n tld-lab images ls

# Inspect raw image metadata (target manifest digest, labels, created time)
ctr -n tld-lab images info docker.io/library/alpine:3.18.5

# List raw content-addressed blobs (manifests, configs, compressed layers)
ctr -n tld-lab content ls

# Unpack an image's layers into the overlayfs snapshotter
ctr -n tld-lab images unpack docker.io/library/alpine:3.18.5
```

---

## Lab Tasks

### Task 1: List containerd-Managed Images (`dkr-list-containerd-managed-images`)

1. Start the lab:
   ```bash
   tld start dkr-list-containerd-managed-images
   ```
2. List images in the isolated `tld-lab` containerd namespace (`ctr -n tld-lab images ls`) and save the output to `$HOME/cr-labs/ctrd-imgs/images.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect containerd Content Store (`dkr-inspect-containerd-content-store`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-containerd-content-store
   ```
2. List blobs in containerd's content store (`ctr -n tld-lab content ls`) and save the output to `$HOME/cr-labs/ctrd-content/blobs.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Examine containerd Image Metadata (`dkr-examine-containerd-image-metadata`)

1. Start the lab:
   ```bash
   tld start dkr-examine-containerd-image-metadata
   ```
2. Inspect `docker.io/library/alpine:3.18.5` in the `tld-lab` namespace (`ctr -n tld-lab images info ...`) and save its JSON metadata to `$HOME/cr-labs/ctrd-img-meta/info.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Trace containerd Image Unpacking (`dkr-trace-containerd-image-unpacking`)

1. Start the lab:
   ```bash
   tld start dkr-trace-containerd-image-unpacking
   ```
2. Unpack `docker.io/library/alpine:3.18.5` in `tld-lab` using `ctr -n tld-lab images unpack` and record the resulting `overlayfs` snapshots (`ctr -n tld-lab snapshots ls`) in `$HOME/cr-labs/unpack/snapshots.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

