# Buildx Cache and Troubleshooting

Multi-platform builds multiply build time unless cache is managed properly, and introduce platform-specific failure modes such as missing `ARG TARGETPLATFORM` declarations, `--load` errors on multi-arch builds, and single-platform tags masquerading as multi-platform indexes.

---

## Multi-Platform Cache Export and Import

When building for `linux/amd64,linux/arm64` with a `docker-container` builder, `--cache-to type=local,dest=./bx-cache,mode=max` stores per-platform cache layers cleanly:

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --cache-to type=local,dest=./bx-cache,mode=max \
  --output type=oci,dest=./out.tar .
```

Subsequent builds import that cache via `--cache-from type=local,src=./bx-cache`.

---

## Common Multi-Platform Failure Modes

1. **`docker buildx build --platform linux/amd64,linux/arm64 --load` fails:**
   Classic Docker Engine image stores cannot load a multi-platform OCI index. Use `--push` or `--output type=oci,dest=...` instead.
2. **Missing platform variant in registry:**
   A team built with `--platform linux/amd64` only, so `docker pull --platform linux/arm64` fails with `no matching manifest for linux/arm64 in the manifest list entries`. Verify published platforms with `docker buildx imagetools inspect <ref>`.
3. **`localhost:5000` unreachable from `docker-container` builder:**
   Recreate the builder with `--driver-opt network=host`.

---

## Lab Tasks

### Task 1: Configure Buildx Cache Export and Import (`dkr-configure-buildx-cache-export-and-import`)

1. Start the lab:
   ```bash
   tld start dkr-configure-buildx-cache-export-and-import
   ```
2. Build `$HOME/bx-labs/bx-cache` for `linux/amd64,linux/arm64` exporting cache to `./bx-cache`, then rebuild importing from `./bx-cache` and save the `--progress=plain` log to `warm-rebuild.log`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Debug Buildx Platform Build Failure (`dkr-debug-buildx-platform-build-failure`)

1. Start the lab:
   ```bash
   tld start dkr-debug-buildx-platform-build-failure
   ```
2. Diagnose why `$HOME/bx-labs/debug-plat/Dockerfile` produces an empty `/etc/arch` (missing `ARG TARGETPLATFORM`) and fix it so `out.tar` builds cleanly for `linux/amd64,linux/arm64`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Diagnose Missing Platform Image Variant (`dkr-diagnose-missing-platform-image-variant`)

1. Start the lab:
   ```bash
   tld start dkr-diagnose-missing-platform-image-variant
   ```
2. Inspect `localhost:5000/broken-mp:1.0` to identify why `linux/arm64` is missing, then rebuild and push both `linux/amd64,linux/arm64` to `localhost:5000/broken-mp:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

