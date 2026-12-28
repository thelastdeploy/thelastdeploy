# BuildKit Mounts and Execution Features

BuildKit extends `RUN` with `--mount=type=...` options that attach specialized filesystems **only for the duration of that single `RUN` instruction**. This avoids bloating image layers with package caches, intermediate build scripts, or temporary scratch files.

---

## Cache Mounts (`--mount=type=cache`)

A **cache mount** persists a directory (such as `/var/cache/apk`, `/root/.cache/pip`, or `/root/.npm`) across builds on the same BuildKit worker:

```dockerfile
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=cache,target=/var/cache/mycache \
    echo "cached-artifact" >> /var/cache/mycache/history.log && \
    wc -l < /var/cache/mycache/history.log > /etc/cache-runs
```

Key properties:

- Contents of `target=` are **not** saved into the image layer.
- Subsequent builds reuse the persistent cache directory even when earlier `COPY` instructions invalidate the `RUN` step.
- Use `sharing=locked` if concurrent builds might write to the same cache directory simultaneously.

---

## Bind Mounts (`--mount=type=bind`)

A **bind mount** mounts files from the build context (or another stage via `from=`) directly into the `RUN` container **without creating a `COPY` layer**:

```dockerfile
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=bind,source=scripts/setup.sh,target=/tmp/setup.sh \
    sh /tmp/setup.sh > /etc/setup-result
```

- Read-only by default (`rw` can be enabled, though changes do not modify the host context).
- Eliminates the classic `COPY script.sh /tmp/ && RUN /tmp/script.sh && rm /tmp/script.sh` anti-pattern.

---

## Tmpfs Mounts (`--mount=type=tmpfs`)

A **tmpfs mount** creates an in-memory temporary filesystem at `target=` for scratch data that should never be written to an image layer:

```dockerfile
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=tmpfs,target=/tmp/scratch \
    echo "ephemeral" > /tmp/scratch/work.txt && \
    echo "done" > /etc/tmpfs-ok
```

When `RUN` exits, `/tmp/scratch` disappears completely—no cleanup commands required.

---

## Lab Tasks

### Task 1: Use BuildKit Cache Mount (`dkr-use-buildkit-cache-mount`)

1. Start the lab:
   ```bash
   tld start dkr-use-buildkit-cache-mount
   ```
2. Update `$HOME/bk-labs/cache-mount/Dockerfile` to use `RUN --mount=type=cache,target=/var/cache/bkdemo` and verify that the cache persists across two `--no-cache` builds of `bk-cache-mount:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Use BuildKit Bind Mount (`dkr-use-buildkit-bind-mount`)

1. Start the lab:
   ```bash
   tld start dkr-use-buildkit-bind-mount
   ```
2. Update `$HOME/bk-labs/bind-mount/Dockerfile` to run `generate.sh` from the build context using `RUN --mount=type=bind` without `COPY`ing `generate.sh` into the image, and build `bk-bind-mount:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Use BuildKit Tmpfs Mount (`dkr-use-buildkit-tmpfs-mount`)

1. Start the lab:
   ```bash
   tld start dkr-use-buildkit-tmpfs-mount
   ```
2. Update `$HOME/bk-labs/tmpfs-mount/Dockerfile` to write scratch data inside `RUN --mount=type=tmpfs,target=/tmp/scratch` and build `bk-tmpfs-mount:1.0` so `/etc/tmpfs-done` exists while `/tmp/scratch/temp.dat` does not persist.
3. Validate your solution:
   ```bash
   tld check
   ```

