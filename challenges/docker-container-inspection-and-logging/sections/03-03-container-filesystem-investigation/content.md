## Container Filesystem Investigation

When troubleshooting a container, you often need to see which files were modified in its writable layer (`docker diff`) or extract config/log files (`docker cp`)—even after the container has stopped.

---

## 1. Inspecting Writable Layer Changes with `docker diff`

`docker diff <container>` lists every filesystem change in the container's writable layer compared to its base image:

- `A`: File or directory **Added**
- `C`: File or directory **Changed**
- `D`: File or directory **Deleted**

```bash
docker diff my-app
```

---

## 2. Copying Files with `docker cp`

`docker cp` copies files in either direction between the host and a container—**and it works on stopped containers too**, because their writable layer remains on disk until `docker rm`:

```bash
# Container -> Host
docker cp my-app:/opt/report.txt "$HOME/insp-labs/report.txt"

# Host -> Container
docker cp "$HOME/insp-labs/host_note.txt" my-app:/opt/host_note.txt
```

---

## Lab Tasks

### Task 1: Explore container filesystem (`dkr-explore-container-filesystem`)

1. Start the lab:

   ```bash
   tld start dkr-explore-container-filesystem
   ```

2. Container `insp-fs-app` is running and has had files added/modified in its writable layer.
3. Inspect the filesystem changes in `insp-fs-app`'s writable layer and save the diff output to `$HOME/insp-labs/fs_diff.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Copy files between host and container (`dkr-copy-files-between-host-and-container`)

1. Start the lab:

   ```bash
   tld start dkr-copy-files-between-host-and-container
   ```

2. Container `insp-cp-app` has `/opt/report.txt`, and the host has `$HOME/insp-labs/host_note.txt`.
3. Use `docker cp` to:
   - Copy `insp-cp-app:/opt/report.txt` to `$HOME/insp-labs/report.txt`
   - Copy `$HOME/insp-labs/host_note.txt` to `insp-cp-app:/opt/host_note.txt`
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate stopped container filesystem (`dkr-investigate-stopped-container-filesystem`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-stopped-container-filesystem
   ```

2. Container `insp-stopped-fs` has exited after writing `/var/log/crash.log`.
3. Without starting `insp-stopped-fs`, extract `/var/log/crash.log` to `$HOME/insp-labs/crash.log` using `docker cp`.
4. Validate your solution:

   ```bash
   tld check
   ```

