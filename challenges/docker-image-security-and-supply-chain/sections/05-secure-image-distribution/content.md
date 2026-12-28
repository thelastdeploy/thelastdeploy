# Secure Image Distribution

Once an image is scanned and signed, distribution controls ensure the **exact** verified artifact—not a mutated tag or untrusted third-party mirror—is what gets pulled and deployed.

---

## Immutable Digest Pinning

```bash
# Resolve the immutable RepoDigest
docker inspect --format '{{index .RepoDigests 0}}' localhost:5000/myapp:1.0

# Pull strictly by digest
docker pull localhost:5000/myapp@sha256:...
```

When you reference `@sha256:...` in a `Dockerfile` (`FROM alpine@sha256:...`) or `compose.yaml`, Docker verifies the downloaded manifest against that SHA-256 hash before running anything.

---

## Enforcing Trusted Image Sources

Organizations restrict `FROM` and `image:` references to approved registries (e.g., `localhost:5000/`, `ghcr.io/myorg/`) so developers and CI pipelines cannot accidentally pull unvetted images from arbitrary public namespaces.

---

## Lab Tasks

### Task 1: Inspect Registry Image Digests (`dkr-inspect-registry-image-digests`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-registry-image-digests
   ```
2. Resolve the immutable `RepoDigest` of `localhost:5000/sc-digest:1.0` and save it to `$HOME/sc-labs/digests/digest.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Pull Images by Immutable Digest (`dkr-pull-images-by-immutable-digest`)

1. Start the lab:
   ```bash
   tld start dkr-pull-images-by-immutable-digest
   ```
2. Pull `localhost:5000/sc-pin` using its exact `@sha256:...` digest from `$HOME/sc-labs/pull-digest/expected-digest.txt` and record the pulled image ID in `pulled-id.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Verify Image Platform and Manifest (`dkr-verify-image-platform-and-manifest`)

1. Start the lab:
   ```bash
   tld start dkr-verify-image-platform-and-manifest
   ```
2. Inspect `sc-plat:1.0` using `docker image inspect` to verify `Os`/`Architecture` (`linux/amd64` or host arch) and record it in `$HOME/sc-labs/plat-verify/platform.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Enforce Image Source Allowlist (`dkr-enforce-image-source-allowlist`)

1. Start the lab:
   ```bash
   tld start dkr-enforce-image-source-allowlist
   ```
2. Create an executable script `$HOME/sc-labs/allowlist/check-source.sh` that accepts an image reference `$1` and exits `0` only if it starts with `localhost:5000/` or `docker.io/library/`, and non-zero otherwise.
3. Validate your solution:
   ```bash
   tld check
   ```

