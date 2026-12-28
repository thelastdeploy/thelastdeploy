## Tmpfs Mounts and Ephemeral Storage

A **`tmpfs` mount** is stored in the host's **RAM** (not on disk and not in the container's writable layer). It is ideal for sensitive runtime tokens, session caches, or high-speed scratch files that must never touch persistent storage.

---

## 1. Creating a `tmpfs` Mount

```bash
# Short syntax
docker run -d --name cache-app --tmpfs /tmp/cache alpine:3.18.5 sleep 1000

# Explicit --mount syntax
docker run -d --name cache-app \
  --mount type=tmpfs,destination=/tmp/cache \
  alpine:3.18.5 sleep 1000
```

---

## 2. Ephemerality on Stop / Restart

Because `tmpfs` lives in volatile memory tied to the container's running mount namespace, **restarting or stopping the container wipes all data inside the `tmpfs` mount**.

---

## 3. Configuring `tmpfs` Size and Mode Options

Always cap `tmpfs` size in production so a runaway process cannot exhaust host RAM:

```bash
# --mount syntax (size in bytes: 64 MiB = 67108864)
docker run -d --name ram-app \
  --mount type=tmpfs,destination=/mnt/ram,tmpfs-size=67108864 \
  alpine:3.18.5 sleep 1000

# --tmpfs syntax
docker run -d --name ram-app --tmpfs /mnt/ram:size=64m alpine:3.18.5 sleep 1000
```

---

## Lab Tasks

### Task 1: Create tmpfs mount (`dkr-create-tmpfs-mount`)

1. Start the lab:

   ```bash
   tld start dkr-create-tmpfs-mount
   ```

2. Run a detached `alpine:3.18.5` container named `bm-tmpfs-app` (`sleep 1000`) with a `tmpfs` mount at `/tmp/cache`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Verify tmpfs data ephemerality (`dkr-verify-tmpfs-data-ephemerality`)

1. Start the lab:

   ```bash
   tld start dkr-verify-tmpfs-data-ephemerality
   ```

2. Container `bm-tmpfs-ephem` is running with a `tmpfs` mount at `/run/secrets`.
3. Write `token=abc` to `/run/secrets/token.txt` inside `bm-tmpfs-ephem`, then restart the container.
4. Confirm `/run/secrets/token.txt` no longer exists and record `persisted_after_restart=no` in `$HOME/bm-labs/tmpfs_ephem.txt`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure tmpfs mount options (`dkr-configure-tmpfs-mount-options`)

1. Start the lab:

   ```bash
   tld start dkr-configure-tmpfs-mount-options
   ```

2. Run a detached `alpine:3.18.5` container named `bm-tmpfs-opts` (`sleep 1000`) with a `tmpfs` mount at `/mnt/ram` limited to `64m` (`67108864` bytes).
3. Verify the mount size inside the container is `64` MB.
4. Validate your solution:

   ```bash
   tld check
   ```

