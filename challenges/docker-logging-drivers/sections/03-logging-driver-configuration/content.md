# Logging Driver Configuration

Docker lets you set a **daemon-wide default** logging driver in `/etc/docker/daemon.json` and override it **per container** with `--log-driver` and `--log-opt` (or `logging:` in Docker Compose).

---

## Precedence and Recreation Rule

1. **Container flags override daemon defaults:** `--log-driver` and `--log-opt` passed to `docker run` take precedence over `/etc/docker/daemon.json`.
2. **Existing containers are NOT updated automatically:** Changing `/etc/docker/daemon.json` and restarting `dockerd` only affects **newly created** containers. Existing containers retain the `LogConfig` they were created with until you remove and recreate them.

---

## Common `--log-opt` Options

```bash
docker run -d --name api \
  --log-driver=json-file \
  --log-opt max-size=10m \
  --log-opt max-file=3 \
  --log-opt labels=env,service \
  --label env=prod --label service=api \
  alpine:3.18.5 sleep infinity
```

---

## Lab Tasks

### Task 1: Set Container Logging Driver (`dkr-set-container-logging-driver`)

1. Start the lab:
   ```bash
   tld start dkr-set-container-logging-driver
   ```
2. Configure `compose.yaml` in `$HOME/log-labs/set-drv` so `app` uses the `local` logging driver (`logging.driver: local`) and start it.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Logging Driver Options (`dkr-configure-logging-driver-options`)

1. Start the lab:
   ```bash
   tld start dkr-configure-logging-driver-options
   ```
2. Start `log-opts-app` with `--log-driver=json-file`, `--log-opt max-size=5m`, `--log-opt max-file=2`, and `--log-opt labels=tier` (`--label tier=backend`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure Daemon Default Logging Driver (`dkr-configure-daemon-default-logging-driver`)

1. Start the lab:
   ```bash
   tld start dkr-configure-daemon-default-logging-driver
   ```
2. Configure the staged daemon config `$HOME/log-labs/daemon-cfg/daemon.json` with `"log-driver": "local"` and `"log-opts": {"max-size": "10m", "max-file": "3"}`, and verify JSON validity.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Verify Container Logging Configuration (`dkr-verify-container-logging-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-verify-container-logging-configuration
   ```
2. Inspect `HostConfig.LogConfig` on `log-verify-ctr` and write its JSON output to `$HOME/log-labs/verify-cfg/logconfig.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

