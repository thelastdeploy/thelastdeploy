# BuildKit Debugging and Optimization

When a BuildKit build fails or runs slowly, knowing how to inspect step timings, cache hits/misses, and context transfers lets you pinpoint bottlenecks quickly.

---

## Debugging BuildKit Build Failures

In default `auto`/`tty` mode, BuildKit collapses completed or failed step logs. To see the full error context:

1. Re-run with `--progress=plain` so every `RUN` command's stdout and stderr are printed verbatim.
2. Check which vertex failed (`ERROR: process "/bin/sh -c ..." did not complete successfully: exit code: ...`).
3. Verify whether the failure is a missing build-context file (check `.dockerignore`), a missing `--secret` or `--build-arg`, or a broken `RUN` command.

---

## Analyzing BuildKit Build Steps

Every vertex in `--progress=plain` output shows:

- **Step index and stage/command:** e.g. `#5 [3/4] RUN ...`
- **`CACHED` marker:** Indicates BuildKit reused an existing layer/cache entry instead of re-executing.
- **`DONE X.Xs`:** Exact wall-clock duration of that vertex.

Comparing `--progress=plain` logs across two consecutive builds shows you immediately which steps are `CACHED` and which steps are invalidating downstream layers.

---

## Optimizing BuildKit Build Performance

1. **Order instructions from least-frequently changed to most-frequently changed**, so `COPY . /app` does not invalidate dependency installation or setup steps.
2. **Use `RUN --mount=type=cache`** for package/artifact caches so even uncached rebuilds reuse downloaded artifacts.
3. **Use `RUN --mount=type=bind`** instead of copying temporary build scripts into layers.
4. **Exclude unnecessary files with `.dockerignore`** so BuildKit streams minimal context over the socket.

---

## Lab Tasks

### Task 1: Debug BuildKit Build Failure (`dkr-debug-buildkit-build-failure`)

1. Start the lab:
   ```bash
   tld start dkr-debug-buildkit-build-failure
   ```
2. Diagnose why `$HOME/bk-labs/debug-fail` fails to build using `--progress=plain`, fix the `Dockerfile` / context issue, and build `bk-debug-fixed:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Analyze BuildKit Build Steps (`dkr-analyze-buildkit-build-steps`)

1. Start the lab:
   ```bash
   tld start dkr-analyze-buildkit-build-steps
   ```
2. Build `$HOME/bk-labs/analyze-steps` as `bk-analyze:1.0` twice: capture the cold build (`--no-cache --progress=plain`) to `cold.log` and the warm cached build (`--progress=plain`) to `warm.log`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Optimize BuildKit Build Performance (`dkr-optimize-buildkit-build-performance`)

1. Start the lab:
   ```bash
   tld start dkr-optimize-buildkit-build-performance
   ```
2. Optimize `$HOME/bk-labs/optimize-bk/Dockerfile` by moving the stable dependency step before `COPY app.txt`, adding a `--mount=type=cache` mount, and building `bk-optimized:1.0` cleanly.
3. Validate your solution:
   ```bash
   tld check
   ```

