## Docker Daemon Configuration

The primary configuration file for `dockerd` is `/etc/docker/daemon.json`. It controls engine-wide defaults such as log rotation, storage location, live-restore behavior, and registry mirrors.

---

## 1. Configuring Log Rotation in `/etc/docker/daemon.json`

By default, Docker's `json-file` logging driver does **not** limit log file size—a noisy container can fill up the host disk. Setting `max-size` and `max-file` in `/etc/docker/daemon.json` enforces rotation for all new containers:

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "20m",
    "max-file": "5"
  }
}
```

After editing `/etc/docker/daemon.json`, restart `docker.service` so `dockerd` applies the updated settings.

---

## 2. Validating `/etc/docker/daemon.json` Before Restarting

Never restart `docker.service` blindly after editing `daemon.json`. Validate both JSON syntax and Docker's schema first:

```bash
# Check JSON syntax
jq empty /etc/docker/daemon.json

# Validate against dockerd's configuration parser
dockerd --validate --config-file /etc/docker/daemon.json
```

`dockerd --validate` catches not only JSON syntax errors, but also unknown keys and invalid option types without touching the running daemon.

---

## 3. Changing `data-root`

By default, Docker stores all images, containers, volumes, and build cache under `/var/lib/docker`. On production hosts, you often move this to a dedicated larger disk by setting `data-root`:

```json
{
  "data-root": "/var/lib/docker-custom"
}
```

After restarting `docker.service`, verify the active root directory with:

```bash
docker info --format '{{.DockerRootDir}}'
```

---

## Lab Tasks

### Task 1: Configure Docker daemon (`dkr-configure-docker-daemon`)

1. Start the lab:

   ```bash
   tld start dkr-configure-docker-daemon
   ```

2. Create `/etc/docker/daemon.json` with:
   - `"log-driver": "json-file"`
   - `"log-opts"` containing `"max-size": "20m"` and `"max-file": "5"`
3. Validate the configuration file and restart `docker.service`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Validate daemon configuration (`dkr-validate-daemon-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-validate-daemon-configuration
   ```

2. `/etc/docker/daemon.json` contains a syntax error alongside `"live-restore": true`.
3. Validate `/etc/docker/daemon.json` to locate and fix the syntax error while preserving `"live-restore": true`.
4. Confirm `dockerd` configuration validation exits with status `0`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure Docker data-root (`dkr-configure-docker-data-root`)

1. Start the lab:

   ```bash
   tld start dkr-configure-docker-data-root
   ```

2. Create the directory `/var/lib/docker-custom`.
3. Configure `/etc/docker/daemon.json` with `"data-root": "/var/lib/docker-custom"` and restart `docker.service`.
4. Verify the active Docker root directory reports `/var/lib/docker-custom`.
5. Validate your solution:

   ```bash
   tld check
   ```

