# User Identity and Filesystem Security

Running as `UID 0` (`root`) with a writable root filesystem gives an attacker who compromises an application the ability to install tools, overwrite binaries, and write payloads anywhere in the container layer.

---

## Non-Root Identity (`--user`)

Override the image's default user at runtime with `--user <uid>:<gid>`:

```bash
docker run -d --name nonroot-app --user 10001:10001 alpine:3.18.5 sleep infinity
```

---

## Read-Only Root Filesystem + Scoped `tmpfs`

Pair `--read-only` with narrowly scoped `--tmpfs` mounts (`noexec,nosuid,size=16m`) for directories the application genuinely needs to write to:

```bash
docker run -d --name ro-app \
  --user 10001:10001 \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=16m \
  alpine:3.18.5 sleep infinity
```

---

## Lab Tasks

### Task 1: Run Container with Non-Root User (`dkr-run-container-with-non-root-user`)

1. Start the lab:
   ```bash
   tld start dkr-run-container-with-non-root-user
   ```
2. Launch `hrd-nonroot` from `alpine:3.18.5` with `--user 10001` (`sleep infinity`) and verify `id -u` returns `10001`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Container User and Group (`dkr-configure-container-user-and-group`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-user-and-group
   ```
2. Launch `hrd-uid-gid` from `alpine:3.18.5` with `--user 10001:20002` (`sleep infinity`) and verify `id -u` is `10001` and `id -g` is `20002`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Enable Read-Only Container Filesystem (`dkr-enable-read-only-container-filesystem`)

1. Start the lab:
   ```bash
   tld start dkr-enable-read-only-container-filesystem
   ```
2. Launch `hrd-ro-fs` from `alpine:3.18.5` with `--read-only` (`sleep infinity`) and verify writes to `/tmp` or `/etc` are rejected.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Provide Writable Tmpfs Directories (`dkr-provide-writable-tmpfs-directories`)

1. Start the lab:
   ```bash
   tld start dkr-provide-writable-tmpfs-directories
   ```
2. Launch `hrd-tmpfs-app` from `alpine:3.18.5` with `--read-only` and `--tmpfs /var/run/app:rw,noexec,nosuid,size=8m` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

