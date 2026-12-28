## Image Digests and Distribution

Tags like `:1.0` or `:latest` are human-friendly pointers that can be overwritten in a registry. An **image digest** (`sha256:<64-hex-chars>`) is a cryptographic hash of the image manifest—making it **immutable**.

---

## 1. Inspecting RepoDigests

An image only gets a `RepoDigest` once it has been pushed to or pulled from a registry:

```bash
docker image inspect localhost:5000/dist/alpine:1.0 --format '{{index .RepoDigests 0}}'
```

Example output:

```text
localhost:5000/dist/alpine@sha256:abcdef...
```

---

## 2. Pulling by Digest (`@sha256:...`)

To guarantee you pull the exact bit-for-bit manifest you tested in staging, reference the image by digest instead of tag:

```bash
docker pull localhost:5000/dist/pinned@sha256:<digest>
```

Even if someone overwrites the `:1.0` tag in the registry later, pulling by digest always retrieves the exact original manifest (or fails if removed).

---

## Lab Tasks

### Task 1: Inspect image digests (`dkr-inspect-image-digests`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-image-digests
   ```

2. `localhost:5000/dist/alpine:1.0` has been pushed to the local registry. Inspect its `RepoDigests`.
3. Save the full `RepoDigest` string (`localhost:5000/dist/alpine@sha256:...`) to `$HOME/reg-labs/image_digest.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Pull images by digest (`dkr-pull-images-by-digest`)

1. Start the lab:

   ```bash
   tld start dkr-pull-images-by-digest
   ```

2. The digest of `localhost:5000/dist/pinned:1.0` in the local registry is saved in `$HOME/reg-labs/pinned_digest.txt`.
3. Pull `localhost:5000/dist/pinned` **by that immutable digest**.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Compare image tags and digests (`dkr-compare-image-tags-and-digests`)

1. Start the lab:

   ```bash
   tld start dkr-compare-image-tags-and-digests
   ```

2. Two images from `localhost:5000/dist/app` (`v1` and `v2`) are present locally and in the local registry.
3. Inspect `RepoDigests` for both `localhost:5000/dist/app:v1` and `localhost:5000/dist/app:v2` and save their `sha256:...` digests to `$HOME/reg-labs/compare_digests.txt`:
   ```text
   v1_digest=sha256:...
   v2_digest=sha256:...
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

