# Advanced Build Cache Management

In ephemeral CI runners or fresh developer machines, local Docker layer caches start empty. BuildKit solves this by decoupling the build cache from local image storage, allowing you to **export** and **import** cache metadata and layers using external cache backends.

---

## Cache Export and Import (`--cache-to` / `--cache-from`)

With `docker buildx build`, you can export cache during a build and import it in a subsequent build:

```bash
# Export cache to a local directory (requires docker-container driver)
docker buildx build \
  --cache-to type=local,dest=./bk-cache,mode=max \
  --load -t myapp:1.0 .

# Import cache on a fresh build
docker buildx build \
  --cache-from type=local,src=./bk-cache \
  --load -t myapp:1.0 .
```

| Cache Backend (`type=`) | Where Cache Lives | Notes |
| :--- | :--- | :--- |
| `inline` | Embedded inside the output image manifest | Simple; works with `mode=min` only |
| `local` | Local filesystem directory (`dest=` / `src=`) | Great for CI workspace caching; supports `mode=max` |
| `registry` | Remote OCI registry (`ref=...`) | Shared across CI runners and team machines |

---

## Cache Modes: `min` vs. `max`

- **`mode=min` (default):** Only exports layers that are part of the final output image.
- **`mode=max`:** Exports layers for **all** intermediate build steps and stages, maximizing cache reuse on multi-step or multi-stage builds.

---

## Inspecting and Pruning BuildKit Cache

BuildKit stores its local cache separately from `docker images`. Use `docker buildx du` and `docker buildx prune` (or `docker builder prune`) to manage disk usage:

```bash
# Inspect BuildKit cache disk usage
docker buildx du

# Remove unused BuildKit cache entries older than 24h
docker buildx prune --filter "until=24h" -f

# Remove all unused BuildKit build cache
docker buildx prune -f
```

---

## Lab Tasks

### Task 1: Export BuildKit Cache (`dkr-export-buildkit-cache`)

1. Start the lab:
   ```bash
   tld start dkr-export-buildkit-cache
   ```
2. Build `$HOME/bk-labs/cache-export` as `bk-cache-exp:1.0` and export the BuildKit cache to `$HOME/bk-labs/cache-export/bk-cache` using `type=local,dest=./bk-cache`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Import BuildKit Cache (`dkr-import-buildkit-cache`)

1. Start the lab:
   ```bash
   tld start dkr-import-buildkit-cache
   ```
2. Build `$HOME/bk-labs/cache-import` as `bk-cache-imp:1.0` importing cache from `$HOME/bk-labs/cache-import/bk-cache` (`--cache-from type=local,src=./bk-cache`) and capture the `--progress=plain` build log to `import.log`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure BuildKit Cache Backend (`dkr-configure-buildkit-cache-backend`)

1. Start the lab:
   ```bash
   tld start dkr-configure-buildkit-cache-backend
   ```
2. Build `$HOME/bk-labs/cache-backend` as `bk-cache-max:1.0` exporting cache with `type=local,dest=./cache-max,mode=max` and verify the cache index is created.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Prune BuildKit Build Cache (`dkr-prune-buildkit-build-cache`)

1. Start the lab:
   ```bash
   tld start dkr-prune-buildkit-build-cache
   ```
2. Reclaim all unused BuildKit cache and save the post-prune BuildKit disk usage summary to `$HOME/bk-labs/cache-prune/du-after.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

