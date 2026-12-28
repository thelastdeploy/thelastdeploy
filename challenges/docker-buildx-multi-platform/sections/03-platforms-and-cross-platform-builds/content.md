# Platforms and Cross-Platform Builds

Docker identifies platforms using the `<os>/<architecture>[/<variant>]` format, such as `linux/amd64`, `linux/arm64`, and `linux/arm/v7`.

---

## Automatic BuildKit Platform Arguments

When you invoke `docker buildx build --platform ...`, BuildKit automatically populates several `ARG` variables inside your `Dockerfile` (you only need to declare `ARG <NAME>` to reference them in `RUN`, `ENV`, or `COPY`):

| Variable | Meaning | Example (`amd64` host building `arm64`) |
| :--- | :--- | :--- |
| `BUILDPLATFORM` | Full platform of the build node | `linux/amd64` |
| `TARGETPLATFORM` | Full platform of the target image | `linux/arm64` |
| `TARGETOS` | Target operating system | `linux` |
| `TARGETARCH` | Target CPU architecture | `arm64` |
| `TARGETVARIANT` | Target CPU variant (if any) | `v7` (for `linux/arm/v7`) |

By default, `FROM` uses `TARGETPLATFORM`. Using `FROM --platform=$BUILDPLATFORM` pins a stage to the host architecture—essential for fast cross-compilation.

---

## Building Multi-Platform Archives Locally

To build a multi-platform image without pushing to a remote registry, export it as an OCI layout tarball:

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --output type=oci,dest=./multiarch.tar \
  -t myapp:1.0 .
```

---

## Lab Tasks

### Task 1: Inspect Supported Build Platforms (`dkr-inspect-supported-build-platforms`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-supported-build-platforms
   ```
2. Bootstrap the active builder with `docker buildx inspect --bootstrap` and save the `Platforms:` line to `$HOME/bx-labs/platforms/supported.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Build Image for amd64 and arm64 (`dkr-build-image-for-amd64-and-arm64`)

1. Start the lab:
   ```bash
   tld start dkr-build-image-for-amd64-and-arm64
   ```
2. Build `$HOME/bx-labs/amd64-arm64` for `--platform linux/amd64,linux/arm64` and export the multi-platform OCI archive to `$HOME/bx-labs/amd64-arm64/out.tar` using `--output type=oci,dest=./out.tar`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure BUILDPLATFORM and TARGETPLATFORM (`dkr-configure-build-platform-and-target-platform`)

1. Start the lab:
   ```bash
   tld start dkr-configure-build-platform-and-target-platform
   ```
2. Update `$HOME/bx-labs/plat-args/Dockerfile` to use `FROM --platform=$BUILDPLATFORM` and record `${BUILDPLATFORM}->${TARGETPLATFORM}` into `/etc/plat-info`, then build for `linux/arm64` (`--output type=oci,dest=./arm64.tar`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Inspect Platform-Specific Build Results (`dkr-inspect-platform-specific-build-results`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-platform-specific-build-results
   ```
2. Extract and inspect the OCI `index.json` inside `$HOME/bx-labs/inspect-results/bundle.tar` to verify both `amd64` and `arm64` manifests are present, and record the sorted platform names (`linux/amd64` and `linux/arm64`) one per line in `$HOME/bx-labs/inspect-results/platforms.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

