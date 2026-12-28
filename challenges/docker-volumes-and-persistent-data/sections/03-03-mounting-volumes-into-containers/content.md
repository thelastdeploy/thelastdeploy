## Mounting Volumes into Containers

To use a Docker volume, attach it to a container directory at `docker run` time using `-v` or `--mount`.

---

## 1. `-v` vs. `--mount` Syntax

Both flags attach a named volume to a container path:

```bash
# Using -v (short syntax)
docker run -d --name web -v vol-web-data:/var/lib/app alpine:3.18.5 sleep 1000

# Using --mount (explicit key=value syntax)
docker run -d --name web \
  --mount type=volume,source=vol-web-data,target=/var/lib/app \
  alpine:3.18.5 sleep 1000
```

`--mount` is more verbose but fails immediately with a clear error if a path or option is mistyped.

---

## 2. Read-Only Mounts and Sharing Across Containers

Multiple containers can mount the same named volume simultaneously—for example, a writer container with read-write access and a reader/sidecar container with read-only access (`:ro` or `,readonly`):

```bash
docker run -d --name reader -v vol-shared:/shared:ro alpine:3.18.5 sleep 1000
```

---

## Lab Tasks

### Task 1: Mount volume into container (`dkr-mount-volume-into-container`)

1. Start the lab:

   ```bash
   tld start dkr-mount-volume-into-container
   ```

2. Create a volume named `vol-web-data` (if not already created) and run a detached `alpine:3.18.5` container named `vol-web-app` executing `sleep 1000` with `vol-web-data` mounted at `/var/lib/app`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Persist container data with volumes (`dkr-persist-container-data-with-volumes`)

1. Start the lab:

   ```bash
   tld start dkr-persist-container-data-with-volumes
   ```

2. Volume `vol-persist-db` exists. Run a temporary container mounting `vol-persist-db` at `/data` to write `record=101` into `/data/db.txt`, then remove that container.
3. Start a new detached `alpine:3.18.5` container named `vol-persist-reader` executing `sleep 1000` with `vol-persist-db` mounted at `/data` so `/data/db.txt` is readable inside `vol-persist-reader`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Reuse volume across containers (`dkr-reuse-volume-across-containers`)

1. Start the lab:

   ```bash
   tld start dkr-reuse-volume-across-containers
   ```

2. Create a volume named `vol-shared`.
3. Start a detached `alpine:3.18.5` container named `vol-writer` (`sleep 1000`) mounting `vol-shared` at `/shared` (read-write), and write `shared-ok` to `/shared/msg.txt`.
4. Start a second detached `alpine:3.18.5` container named `vol-reader` (`sleep 1000`) mounting `vol-shared` at `/shared` **read-only** (`:ro`).
5. Validate your solution:

   ```bash
   tld check
   ```

