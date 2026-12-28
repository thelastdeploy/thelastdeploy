## Volume Management and Maintenance

Managing stateful workloads in Docker requires knowing how to back up volume contents, restore them onto a new volume, and reclaim disk space from orphaned volumes without touching active data.

---

## 1. Backing Up a Volume with a Temporary Container

Instead of reading `/var/lib/docker/volumes/` directly on the host, use a short-lived container that mounts the target volume read-only and a host backup directory read-write:

```bash
docker run --rm \
  -v vol-backup-src:/data:ro \
  -v "$HOME/vol-labs:/backup" \
  alpine:3.18.5 \
  tar -czf /backup/backup.tar.gz -C /data .
```

---

## 2. Restoring Volume Data

To restore a `.tar.gz` archive into a new volume (`vol-restore-dst`):

```bash
docker volume create vol-restore-dst
docker run --rm \
  -v vol-restore-dst:/data \
  -v "$HOME/vol-labs:/backup:ro" \
  alpine:3.18.5 \
  tar -xzf /backup/seed-backup.tar.gz -C /data
```

---

## 3. Safely Removing Unused Volumes

List unattached (dangling) volumes first before pruning:

```bash
docker volume ls -f dangling=true
docker volume prune -f
```

`docker volume prune` only removes volumes not currently referenced by any container.

---

## Lab Tasks

### Task 1: Backup volume data (`dkr-backup-volume-data`)

1. Start the lab:

   ```bash
   tld start dkr-backup-volume-data
   ```

2. Volume `vol-backup-src` contains `config.yaml` and `state.db`.
3. Use a temporary `alpine:3.18.5` container to archive the contents of `vol-backup-src` into `$HOME/vol-labs/backup.tar.gz`.
4. Verify that `$HOME/vol-labs/backup.tar.gz` lists both `config.yaml` and `state.db`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Restore volume data (`dkr-restore-volume-data`)

1. Start the lab:

   ```bash
   tld start dkr-restore-volume-data
   ```

2. `$HOME/vol-labs/seed-backup.tar.gz` contains an archived `app.dat` file.
3. Create a new volume named `vol-restore-dst` and extract `$HOME/vol-labs/seed-backup.tar.gz` into the root of `vol-restore-dst` using a temporary `alpine:3.18.5` container.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Remove unused volumes safely (`dkr-remove-unused-volumes-safely`)

1. Start the lab:

   ```bash
   tld start dkr-remove-unused-volumes-safely
   ```

2. `vol-active-data` is mounted by `vol-active-app`, while `vol-dangling-a` and `vol-dangling-b` are unused.
3. Inspect dangling volumes and remove `vol-dangling-a` and `vol-dangling-b` without affecting `vol-active-data`.
4. Validate your solution:

   ```bash
   tld check
   ```

