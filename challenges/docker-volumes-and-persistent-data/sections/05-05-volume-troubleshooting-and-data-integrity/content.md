## Volume Troubleshooting and Data Integrity

When a stateful container fails to write data—or loses data after a restart—the root cause is usually one of three issues: an accidental read-only mount, a UID/GID permission mismatch, or a container writing to a non-mounted path.

---

## 1. Read-Only Mounts (`RW: false`)

If a container reports `Read-only file system` when writing to a mounted path, inspect `.Mounts` with `docker inspect`:

```bash
docker inspect my-app --format '{{json .Mounts}}' | jq .
```

Look for `"RW": false`. Mount options cannot be changed on a running container—you must remove and recreate the container without `:ro` (or `readonly`).

---

## 2. UID/GID Permission Mismatches

Containers running as a non-root user (for example `-u 1000:1000`) fail with `Permission denied` if the volume's directory is owned by `root:root` with `0700` permissions.

Fix ownership using a temporary root container:

```bash
docker run --rm -v vol-perm-data:/data alpine:3.18.5 chown -R 1000:1000 /data
```

---

## 3. Verifying Persistence Across Container Replacement

To prove data lives in the volume rather than the container layer, replace the container (`docker rm -f` + `docker run` with the same volume) and verify existing files remain intact.

---

## Lab Tasks

### Task 1: Investigate volume mount issues (`dkr-investigate-volume-mount-issues`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-volume-mount-issues
   ```

2. Container `vol-ro-broken` is running with `vol-ro-target` mounted at `/data` **read-only**.
3. Inspect `vol-ro-broken`'s mounts, remove it, and recreate `vol-ro-broken` (`alpine:3.18.5 sleep 1000`) with `vol-ro-target` mounted at `/data` **read-write**.
4. Inside `vol-ro-broken`, write `fixed` to `/data/status.txt`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Diagnose volume permission problems (`dkr-diagnose-volume-permission-problems`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-volume-permission-problems
   ```

2. Container `vol-perm-app` runs as UID `1000:1000` with `vol-perm-data` mounted at `/data`, which is currently owned by `root:root` (`0700`).
3. Fix the ownership of `/data` inside `vol-perm-data` to `1000:1000` (using a temporary `alpine:3.18.5` container).
4. Verify `vol-perm-app` can write `ok` to `/data/probe.txt`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Verify volume data persistence (`dkr-verify-volume-data-persistence`)

1. Start the lab:

   ```bash
   tld start dkr-verify-volume-data-persistence
   ```

2. Container `vol-integrity-svc` is running with `vol-integrity` mounted at `/data` (which contains `/data/checksum.txt` = `v1-data`).
3. Remove `vol-integrity-svc`, start a fresh `alpine:3.18.5` container named `vol-integrity-svc` (`sleep 1000`) mounting `vol-integrity` at `/data`, and write `v2-verified` to `/data/verify.txt`.
4. Confirm `/data/checksum.txt` still contains `v1-data`.
5. Validate your solution:

   ```bash
   tld check
   ```

