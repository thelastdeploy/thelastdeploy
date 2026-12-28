## Docker Volume Fundamentals

Docker manages volumes through the `docker volume` subcommands: `create`, `ls`, `inspect`, and `rm`.

---

## 1. Creating and Labeling Volumes

```bash
docker volume create --label env=staging vol-app-data
```

Labels make it easy to filter volumes by environment or service (`docker volume ls --filter label=env=staging`).

---

## 2. Inspecting Volumes

`docker volume inspect` reveals the volume driver, host mountpoint, labels, and scope:

```bash
docker volume inspect vol-app-data --format 'driver={{.Driver}} mountpoint={{.Mountpoint}}'
```

---

## 3. Listing and Removing Volumes

Docker **prevents** you from removing a volume that is currently attached to a container (even a stopped one). You can list all volumes with `docker volume ls` and remove unused ones with `docker volume rm <name>`.

---

## Lab Tasks

### Task 1: Create Docker volume (`dkr-create-docker-volume`)

1. Start the lab:

   ```bash
   tld start dkr-create-docker-volume
   ```

2. Create a named Docker volume called `vol-app-data` with label `env=staging`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Inspect Docker volume (`dkr-inspect-docker-volume`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-docker-volume
   ```

2. A volume named `vol-inspect-target` exists. Inspect its `Driver` and `Mountpoint`.
3. Write both to `$HOME/vol-labs/volume_info.txt`:
   ```text
   driver=<driver>
   mountpoint=<mountpoint>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: List and remove volumes (`dkr-list-and-remove-volumes`)

1. Start the lab:

   ```bash
   tld start dkr-list-and-remove-volumes
   ```

2. Three volumes exist: `vol-keep-me` (attached to `vol-keeper`), `vol-old-1`, and `vol-old-2`.
3. Remove `vol-old-1` and `vol-old-2` while keeping `vol-keep-me` intact.
4. Validate your solution:

   ```bash
   tld check
   ```

