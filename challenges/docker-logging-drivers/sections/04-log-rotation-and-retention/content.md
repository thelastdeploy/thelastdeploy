# Log Rotation and Retention

One of the most common production outages on Docker hosts is **disk exhaustion caused by unbounded `json-file` logs**.

---

## `json-file` vs. `local` Rotation Behavior

- **`json-file` does NOT rotate logs by default.** Without `max-size` and `max-file`, a single chatty container can fill the entire `/var/lib/docker` partition.
- **`local` rotates logs automatically** (default `20m` x `5` files = `100m` max, with gzip compression on rotated files).

```bash
# Bound json-file logs to at most 3 files of 1 MB each (3 MB max)
docker run -d --name bounded-logs \
  --log-driver=json-file \
  --log-opt max-size=1m \
  --log-opt max-file=3 \
  alpine:3.18.5 sleep infinity
```

---

## Inspecting Container Log Storage

Every `json-file` container records its active log file path in `.LogPath`:

```bash
docker inspect --format '{{.LogPath}}' bounded-logs
```

When rotation occurs, Docker renames the active file to `<id>-json.log.1`, `<id>-json.log.2`, etc., up to `max-file - 1` rotated files.

---

## Lab Tasks

### Task 1: Configure JSON-File Log Rotation (`dkr-configure-json-file-log-rotation`)

1. Start the lab:
   ```bash
   tld start dkr-configure-json-file-log-rotation
   ```
2. Launch `log-rot-json` with `--log-driver=json-file`, `--log-opt max-size=1m`, and `--log-opt max-file=3`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Local Driver Retention (`dkr-configure-local-driver-retention`)

1. Start the lab:
   ```bash
   tld start dkr-configure-local-driver-retention
   ```
2. Launch `log-rot-local` with `--log-driver=local`, `--log-opt max-size=2m`, `--log-opt max-file=4`, and `--log-opt compress=true`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Inspect Container Log Storage (`dkr-inspect-container-log-storage`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-log-storage
   ```
2. Inspect `LogPath` and its byte size on disk for `log-storage-demo`, saving `<LogPath> <bytes>` to `$HOME/log-labs/log-storage/storage.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Test Container Log Rotation (`dkr-test-container-log-rotation`)

1. Start the lab:
   ```bash
   tld start dkr-test-container-log-rotation
   ```
2. Run `log-rot-test` with `--log-driver=json-file --log-opt max-size=10k --log-opt max-file=2` generating ~25 KB of log output and verify rotated `.1` log files are created in the container's log directory.
3. Validate your solution:
   ```bash
   tld check
   ```

