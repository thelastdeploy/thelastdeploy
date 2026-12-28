## Bind Mount Options and Behavior

Bind mounts have important operational behaviors that differ from Docker volumes—especially around read-only protection, missing host directories, and obscuring existing image files.

---

## 1. Read-Only Bind Mounts

When injecting host configuration files into a container, mount them read-only so the container cannot modify host files:

```bash
docker run -d --name app -v "$HOME/bm-labs/ro-cfg:/etc/app:ro" alpine:3.18.5 sleep 1000
# or
docker run -d --name app --mount type=bind,source="$HOME/bm-labs/ro-cfg",target=/etc/app,readonly alpine:3.18.5 sleep 1000
```

---

## 2. Missing Host Paths: `-v` vs. `--mount`

- **`-v /missing/path:/mnt`**: If `/missing/path` does not exist on the host, Docker silently creates an empty directory owned by `root`.
- **`--mount type=bind,source=/missing/path,target=/mnt`**: Fails immediately with an error if the host source path does not exist, catching path typos early.

---

## 3. Directory Obscuring

If an image already contains files at `/opt/app` and you bind-mount a host directory onto `/opt/app`, the host directory **obscures** (hides) the original image files while the container runs. Unlike named volumes, Docker does **not** copy existing image contents into an empty bind mount.

---

## Lab Tasks

### Task 1: Configure read-only bind mount (`dkr-configure-read-only-bind-mount`)

1. Start the lab:

   ```bash
   tld start dkr-configure-read-only-bind-mount
   ```

2. `$HOME/bm-labs/ro-cfg/app.conf` exists on the host.
3. Run a detached `alpine:3.18.5` container named `bm-ro-app` (`sleep 1000`) with `$HOME/bm-labs/ro-cfg` bind-mounted at `/etc/app` **read-only**.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Compare bind mount path options (`dkr-compare-bind-mount-path-options`)

1. Start the lab:

   ```bash
   tld start dkr-compare-bind-mount-path-options
   ```

2. Observe that `--mount type=bind,source="$HOME/bm-labs/path-test/missing",target=/mnt/data` fails while `missing` does not exist.
3. Create `$HOME/bm-labs/path-test/missing` on the host, then run a detached `alpine:3.18.5` container named `bm-mount-ok` (`sleep 1000`) using `--mount type=bind,source="$HOME/bm-labs/path-test/missing",target=/mnt/data`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate bind mount obscuring (`dkr-investigate-bind-mount-obscuring`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-bind-mount-obscuring
   ```

2. Image `bm-obscure-img:1.0` contains `/opt/app/orig.txt`, while `$HOME/bm-labs/obscure/host.txt` exists on the host.
3. Run a detached container named `bm-obscure-app` from `bm-obscure-img:1.0` (`sleep 1000`) bind-mounting `$HOME/bm-labs/obscure` at `/opt/app`.
4. Inspect `/opt/app` inside `bm-obscure-app` and record whether `orig.txt` and `host.txt` are visible in `$HOME/bm-labs/obscure_result.txt`:
   ```text
   orig_visible=no
   host_visible=yes
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

