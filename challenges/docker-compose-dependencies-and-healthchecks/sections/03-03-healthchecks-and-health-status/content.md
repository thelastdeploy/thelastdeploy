## Healthchecks and Health Status

A **healthcheck** lets Docker periodically run a probe command inside a container to determine whether the application inside is actually ready (`starting` -> `healthy` or `unhealthy`).

---

## 1. Healthcheck Parameters in `compose.yaml`

```yaml
services:
  web:
    image: nginx:alpine
    healthcheck:
      test: ["CMD-SHELL", "wget -qO- http://localhost:80 >/dev/null || exit 1"]
      interval: 2s
      timeout: 2s
      retries: 3
      start_period: 5s
```

- **`test`**: Command to run (`CMD` exec form or `CMD-SHELL` shell form). Exit `0` = healthy, non-zero = failed probe.
- **`interval`**: Time between probes.
- **`timeout`**: Max time a single probe may run before counting as failed.
- **`retries`**: Consecutive failures before transitioning to `unhealthy`.
- **`start_period`**: Grace period during boot where failed probes do not count against `retries`.

---

## Lab Tasks

### Task 1: Define container healthcheck in Compose (`dkr-define-container-healthcheck-in-compose`)

1. Start the lab:

   ```bash
   tld start dkr-define-container-healthcheck-in-compose
   ```

2. In `$HOME/cdh-labs/hc/compose.yaml`, set `name: cdh-hc` and define service `web` (`nginx:alpine`) with a `healthcheck` probing `http://localhost:80` (`interval: 2s`, `timeout: 2s`, `retries: 3`).
3. Start the project in detached mode and wait for `web` to become `healthy`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure healthcheck interval and retries (`dkr-configure-healthcheck-interval-and-retries`)

1. Start the lab:

   ```bash
   tld start dkr-configure-healthcheck-interval-and-retries
   ```

2. In `$HOME/cdh-labs/hc-tune/compose.yaml`, set `name: cdh-hc-tune` and define `svc` (`alpine:3.18.5`, `command: ["sh", "-c", "touch /tmp/ok && sleep 1000"]`) with `healthcheck` checking `["CMD", "test", "-f", "/tmp/ok"]`, `interval: 3s`, and `retries: 4`.
3. Start the project in detached mode and wait for `svc` to report `healthy`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure healthcheck start_period and timeout (`dkr-configure-healthcheck-start-period-and-timeout`)

1. Start the lab:

   ```bash
   tld start dkr-configure-healthcheck-start-period-and-timeout
   ```

2. In `$HOME/cdh-labs/hc-start/compose.yaml`, set `name: cdh-hc-start` and define `slow-svc` (`alpine:3.18.5`, `command: ["sh", "-c", "sleep 3 && touch /tmp/ready && sleep 1000"]`) with `healthcheck` testing `["CMD", "test", "-f", "/tmp/ready"]`, `interval: 1s`, `timeout: 2s`, `retries: 3`, and `start_period: 5s`.
3. Start the project in detached mode and wait for `slow-svc` to become `healthy`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Inspect Compose service health status (`dkr-inspect-compose-service-health-status`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-compose-service-health-status
   ```

2. Project `cdh-hc-insp` is running `app` with an active healthcheck.
3. Inspect `State.Health.Status` and `State.Health.FailingStreak` for `app`, and record them in `$HOME/cdh-labs/health_inspect.txt`:
   ```text
   status=<health-status>
   failing_streak=<streak>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

