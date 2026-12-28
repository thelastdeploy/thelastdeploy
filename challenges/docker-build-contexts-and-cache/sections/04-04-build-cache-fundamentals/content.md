## Build Cache Fundamentals

Docker caches every image layer during `docker build` so repeated builds finish in milliseconds when nothing has changed. Understanding **when a cache hit happens** and **what invalidates it** is essential for fast CI pipelines.

---

## 1. How Docker Build Cache Matching Works

For each instruction in a `Dockerfile`:

- **Base image (`FROM`)**: Matches if the base image digest is unchanged.
- **`RUN` / `ENV` / `WORKDIR`**: Matches if the exact instruction string and parent layer match a cached layer.
- **`COPY` / `ADD`**: Docker computes a checksum of every file being copied. If **any** copied file's contents or permissions change, the cache misses.

Once **any** instruction misses the cache, **all subsequent instructions** in the `Dockerfile` also miss the cache and must re-execute.

---

## 2. Observing Cache Hits with `--progress=plain`

BuildKit's plain output makes cache hits obvious with `CACHED` markers:

```bash
docker build --progress=plain -t bc-cache:1.0 .
```

---

## 3. Bypassing the Cache with `--no-cache`

When a `RUN` command fetches external data or generates a build timestamp, Docker's string-matching cache would reuse the old layer. Use `--no-cache` to force every instruction to run fresh:

```bash
docker build --no-cache -t bc-rebuild:1.1 .
```

---

## Lab Tasks

### Task 1: Observe Docker build cache (`dkr-observe-docker-build-cache`)

1. Start the lab:

   ```bash
   tld start dkr-observe-docker-build-cache
   ```

2. Build `$HOME/bc-labs/cache-obs` as `bc-cache:1.0` once, then run a second build with `--progress=plain` redirecting both stdout and stderr (`2>&1`) to `$HOME/bc-labs/cached_build.log`.
3. Inspect `$HOME/bc-labs/cached_build.log` to see the `CACHED` steps.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Identify build cache invalidation (`dkr-identify-build-cache-invalidation`)

1. Start the lab:

   ```bash
   tld start dkr-identify-build-cache-invalidation
   ```

2. `$HOME/bc-labs/invalidate/` has a `Dockerfile` (`FROM alpine:3.18.5`, `COPY app.txt /app.txt`, `RUN echo "step-after-copy" > /step.txt`) already built as `bc-inv:1.0`.
3. Update `$HOME/bc-labs/invalidate/app.txt` from `v1` to `v2` and rebuild `bc-inv:1.0` with `--progress=plain`.
4. Record what triggered the invalidation and whether the downstream `RUN` rebuilt in `$HOME/bc-labs/invalidation.txt`:
   ```text
   trigger=COPY
   downstream_rebuilt=yes
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Rebuild image after cache invalidation (`dkr-rebuild-image-after-cache-invalidation`)

1. Start the lab:

   ```bash
   tld start dkr-rebuild-image-after-cache-invalidation
   ```

2. `bc-rebuild:1.0` is already built from `$HOME/bc-labs/rebuild/Dockerfile`. Record its current image ID.
3. Rebuild the image as `bc-rebuild:1.1` bypassing the build cache so the `RUN` timestamp instruction executes fresh.
4. Save both image IDs to `$HOME/bc-labs/rebuild_ids.txt`:
   ```text
   old_id=<bc-rebuild:1.0-id>
   new_id=<bc-rebuild:1.1-id>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

