## Build Cache Optimization and Debugging

Fast Docker builds come from **layer ordering**, **clean contexts**, and **controlled cache busting**.

---

## 1. Placing Stable Layers Before Volatile Layers

Every time a developer edits source code, any `COPY src/ ...` instruction invalidates its cache—and every instruction below it. Keep dependency setup (`RUN ...`) above application source `COPY`:

```dockerfile
FROM alpine:3.18.5
RUN mkdir -p /opt/deps && echo "installed" > /opt/deps/manifest.txt
COPY src/ /app/src/
```

Pair this with `.dockerignore` so temporary files (`*.tmp`, `*.log`) don't trigger unnecessary `COPY` invalidations.

---

## 2. How `ARG` Interacts with Build Cache

When an `ARG` value is used inside a `RUN` or `ENV` instruction, changing `--build-arg` invalidates the cache starting at the first instruction that references that `ARG`.

---

## Lab Tasks

### Task 1: Optimize Dockerfile layer cache (`dkr-optimize-dockerfile-layer-cache`)

1. Start the lab:

   ```bash
   tld start dkr-optimize-dockerfile-layer-cache
   ```

2. `$HOME/bc-labs/opt/` has a `Dockerfile` that copies `src/` before running `RUN mkdir -p /opt/deps && echo "installed" > /opt/deps/manifest.txt`, plus a `src/scratch.tmp` file.
3. Update `$HOME/bc-labs/opt/Dockerfile` so the `RUN` instruction comes **before** `COPY src/ /app/src/`, add `*.tmp` to `$HOME/bc-labs/opt/.dockerignore`, and build `bc-opt:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Reorder build instructions for cache (`dkr-reorder-build-instructions-for-cache`)

1. Start the lab:

   ```bash
   tld start dkr-reorder-build-instructions-for-cache
   ```

2. `$HOME/bc-labs/reorder/Dockerfile` currently runs `COPY app.txt /app/app.txt` before two static `RUN` steps.
3. Reorder `$HOME/bc-labs/reorder/Dockerfile` so both `RUN` instructions appear **before** `COPY app.txt /app/app.txt`, and build `bc-reorder:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate build cache behavior (`dkr-investigate-build-cache-behavior`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-build-cache-behavior
   ```

2. `$HOME/bc-labs/investigate/Dockerfile` uses `ARG CACHE_BUST=1` in `RUN echo "step1-$CACHE_BUST" > /s1.txt`.
3. Build `bc-bust:1.0` with default arguments, then build `bc-bust:2.0` with `--build-arg CACHE_BUST=2`.
4. Record the `/s1.txt` output from both images in `$HOME/bc-labs/bust_result.txt`:
   ```text
   v1=<output-from-bc-bust:1.0>
   v2=<output-from-bc-bust:2.0>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

