# Multi-Stage Build Optimization and Troubleshooting

Even with multiple stages, builds can fail on mismatched artifact paths or produce unexpectedly large images if unnecessary files are copied into the final stage.

---

## Troubleshooting `COPY --from` Failures

Common causes of `COPY --from=<stage>` errors:

1. **Wrong stage name or index:** Referencing `--from=build` when the stage was named `AS builder`.
2. **Relative vs. absolute source path:** `WORKDIR /src` in the builder stage does **not** automatically apply to `COPY --from=builder`: `--from` paths are resolved from the stage's root `/` unless you specify the full path (e.g., `/src/out/app`).
3. **File not created in that stage:** A build step wrote output to `/tmp/app` instead of `/out/app`.

To debug quickly, build just the failing stage (`docker build --target builder -t debug-builder .`) and inspect its filesystem (`docker run --rm debug-builder ls -la /out`).

---

## Optimizing Final Image Size

Even in a multi-stage `Dockerfile`, the final stage can still bloat if you:

- Copy an entire directory (`COPY --from=builder /build /app`) instead of only the needed binary or `dist/` directory.
- Run `apk add` or `apt-get` in the final stage without cleaning up or without needing those tools at runtime.
- Leave temporary archives or debug symbols inside the copied artifact.

Use `docker history <image>` to inspect which instruction in the final stage contributed the most bytes.

---

## Lab Tasks

### Task 1: Debug Multi-Stage Artifact Copy Failure (`dkr-debug-multi-stage-artifact-copy-failure`)

1. Start the lab:
   ```bash
   tld start dkr-debug-multi-stage-artifact-copy-failure
   ```
2. Diagnose why `$HOME/msb-labs/debug-copy/Dockerfile` fails during `COPY --from=builder`, fix the stage name and source path, and build `msb-copy-fixed:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Optimize Multi-Stage Image Size (`dkr-optimize-multi-stage-image-size`)

1. Start the lab:
   ```bash
   tld start dkr-optimize-multi-stage-image-size
   ```
2. Optimize `$HOME/msb-labs/optimize-size/Dockerfile` so the final `msb-slim:1.0` image copies only `/build/dist/service.bin` (not the 15 MB `/build/raw-assets.dat` or `/build/temp.tar`) and is under 15 MB total.
3. Validate your solution:
   ```bash
   tld check
   ```

