# Built-in Logging Drivers

Docker ships with three primary local logging modes out of the box: `json-file`, `local`, and `none`.

---

## Comparing `json-file`, `local`, and `none`

| Driver | Storage Format | Default Rotation | `docker logs` Works? | Typical Use Case |
| :--- | :--- | :--- | :--- | :--- |
| `json-file` | JSON lines on disk | **No** (unbounded unless `max-size` set) | Yes | Default Docker CE driver; simple local debugging |
| `local` | Compressed binary proto | **Yes** (100 MB total default: 20m x 5 files) | Yes | High-volume local logging with built-in disk protection |
| `none` | Discards all logs | N/A | **No** | Noisy containers where logs are never needed |

---

## Inspecting a Container's Logging Driver

```bash
docker inspect --format '{{.HostConfig.LogConfig.Type}}' my-container
```

To check the daemon's default logging driver:

```bash
docker info --format '{{.LoggingDriver}}'
```

---

## Lab Tasks

### Task 1: Inspect Container Logging Driver (`dkr-inspect-container-logging-driver`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-logging-driver
   ```
2. Inspect the daemon default logging driver (`docker info`) and `log-inspect-demo`'s driver (`HostConfig.LogConfig.Type`), saving both to `$HOME/log-labs/inspect-drv/driver-info.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure JSON-File Logging (`dkr-configure-json-file-logging`)

1. Start the lab:
   ```bash
   tld start dkr-configure-json-file-logging
   ```
2. Run a container named `log-json-app` using `--log-driver=json-file` that prints `json-log-line` and verify its `LogPath` file contains JSON-formatted log entries.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure Local Logging Driver (`dkr-configure-local-logging-driver`)

1. Start the lab:
   ```bash
   tld start dkr-configure-local-logging-driver
   ```
2. Run a container named `log-local-app` using `--log-driver=local` (`alpine:3.18.5`) and verify `docker logs log-local-app` works.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Compare JSON-File and Local Drivers (`dkr-compare-json-file-and-local-drivers`)

1. Start the lab:
   ```bash
   tld start dkr-compare-json-file-and-local-drivers
   ```
2. Inspect `log-cmp-json` (`json-file`) and `log-cmp-local` (`local`) to compare their `HostConfig.LogConfig.Type` and `LogPath` extensions, recording the comparison in `$HOME/log-labs/cmp-drivers/comparison.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 5: Disable Container Logging (`dkr-disable-container-logging`)

1. Start the lab:
   ```bash
   tld start dkr-disable-container-logging
   ```
2. Run a container named `log-disabled-app` with `--log-driver=none` and verify `docker logs log-disabled-app` reports that logs are unavailable for the `none` driver.
3. Validate your solution:
   ```bash
   tld check
   ```

