# Build and Runtime Separation

The primary goal of multi-stage builds is **strict separation between build-time dependencies and runtime dependencies**.

---

## Build-Time vs. Runtime Dependencies

| Category | Examples | Needed at Runtime? |
| :--- | :--- | :--- |
| **Build-time** | `gcc`, `make`, `go`, `maven`, `webpack`, dev headers, source code | **No** |
| **Runtime** | Compiled static binary, static HTML/JS/CSS bundle, CA certificates, minimal `nginx` or `alpine` | **Yes** |

When you keep build-time tools in a `builder` stage and copy only the compiled output into a clean runtime stage:

- The runtime image shrinks from hundreds of megabytes to a few megabytes.
- There are fewer packages to scan for CVEs.
- No source code or build scripts ship to production.

---

## Minimal Runtime Base Images

Depending on what your artifact needs at runtime, choose the smallest appropriate final `FROM` image:

1. **`scratch`:** Empty filesystem (0 bytes). Ideal for statically compiled binaries (such as Go with `CGO_ENABLED=0` or Rust `musl` binaries).
2. **`alpine` (~7 MB):** Minimal Linux with `musl` libc, `sh`, and `apk`—useful when you need a shell, `ca-certificates`, or lightweight scripting.
3. **Purpose-built minimal servers (e.g., `nginx:alpine`):** Ideal for serving static frontend assets built in an earlier stage.

---

## Comparing Single-Stage vs. Multi-Stage Sizes

Use `docker images` or `docker image inspect --format '{{.Size}}'` to verify that your multi-stage refactor actually reduced image size:

```bash
docker images --format "table {{.Repository}}:{{.Tag}}\t{{.Size}}"
```

---

## Lab Tasks

### Task 1: Separate Compiler and Runtime Dependencies (`dkr-separate-compiler-and-runtime-dependencies`)

1. Start the lab:
   ```bash
   tld start dkr-separate-compiler-and-runtime-dependencies
   ```
2. Refactor `$HOME/msb-labs/separate-deps/Dockerfile` so the simulated toolchain (`build-toolchain.dat` and `/build/src`) stays in the `builder` stage and only `/build/app.out` is copied to `/app/app.out` in `msb-separated:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Create Minimal Runtime Image (`dkr-create-minimal-runtime-image`)

1. Start the lab:
   ```bash
   tld start dkr-create-minimal-runtime-image
   ```
2. Build a `scratch`-based final stage in `$HOME/msb-labs/minimal-runtime/Dockerfile` copying `/bin/busybox` from the `alpine:3.18.5` builder stage so `msb-minimal:1.0` runs `/busybox echo minimal-ok`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Compare Single-Stage and Multi-Stage Images (`dkr-compare-single-stage-and-multi-stage-images`)

1. Start the lab:
   ```bash
   tld start dkr-compare-single-stage-and-multi-stage-images
   ```
2. Build both `msb-single:1.0` (`Dockerfile.single`) and `msb-multi:1.0` (`Dockerfile.multi`) in `$HOME/msb-labs/compare-size`, and record the byte sizes in `size-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

