## Bind Mount Fundamentals

A **bind mount** maps an arbitrary file or directory on the **host** directly into a container path. Unlike Docker volumes, bind mounts are not managed by `docker volume`—both the host and the container see the exact same underlying directory in real time.

---

## 1. Creating a Bind Mount

You can create a bind mount with `-v` or `--mount` using an **absolute** host path:

```bash
# Short syntax
docker run -d --name app -v "$HOME/bm-labs/basic:/app/data" alpine:3.18.5 sleep 1000

# Explicit --mount syntax
docker run -d --name app \
  --mount type=bind,source="$HOME/bm-labs/basic",target=/app/data \
  alpine:3.18.5 sleep 1000
```

---

## 2. Two-Way Synchronization

Because the host directory is mounted directly into the container's mount namespace:

- Edits made on the host appear immediately inside the container.
- Files written inside the container appear immediately on the host.

This makes bind mounts ideal for local development (live code reload) and injecting host configuration files.

---

## Lab Tasks

### Task 1: Create bind mount (`dkr-create-bind-mount`)

1. Start the lab:

   ```bash
   tld start dkr-create-bind-mount
   ```

2. `$HOME/bm-labs/basic/hello.txt` exists on the host.
3. Run a detached `alpine:3.18.5` container named `bm-basic-app` (`sleep 1000`) bind-mounting `$HOME/bm-labs/basic` to `/app/data`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Mount host directory into container (`dkr-mount-host-directory-into-container`)

1. Start the lab:

   ```bash
   tld start dkr-mount-host-directory-into-container
   ```

2. `$HOME/bm-labs/web-src/index.html` exists on the host.
3. Run a detached `alpine:3.18.5` container named `bm-web-app` (`sleep 1000`) using `--mount type=bind,source="$HOME/bm-labs/web-src",target=/srv/www`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Observe bind mount file synchronization (`dkr-observe-bind-mount-file-synchronization`)

1. Start the lab:

   ```bash
   tld start dkr-observe-bind-mount-file-synchronization
   ```

2. Container `bm-sync-app` is running with `$HOME/bm-labs/sync` bind-mounted at `/workspace`.
3. On the **host**, create `$HOME/bm-labs/sync/from_host.txt` containing `host-sync`.
4. Inside **`bm-sync-app`**, create `/workspace/from_container.txt` containing `container-sync`.
5. Validate your solution:

   ```bash
   tld check
   ```

