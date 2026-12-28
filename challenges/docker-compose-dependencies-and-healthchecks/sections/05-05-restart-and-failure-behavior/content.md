## Restart and Failure Behavior

Understanding what happens **after** startup—when a container crashes or a dependency becomes `unhealthy`—is critical for designing resilient Compose stacks.

---

## 1. Restart Policies (`restart:`)

- `no` (default): Never restart automatically.
- `always`: Always restart when stopped (including after daemon restarts).
- `unless-stopped`: Restart automatically unless explicitly stopped by the user.
- `on-failure[:max-retries]`: Restart only on non-zero exit codes.

---

## 2. Runtime Dependency Behavior

`depends_on` is **startup-time only**. If `db` becomes `unhealthy` at runtime after `api` has already started, Compose does **not** automatically stop or restart `api`. Likewise, a failing healthcheck marks the container `unhealthy` in `docker ps`, but does **not** trigger `restart:`—only process exit does.

---

## Lab Tasks

### Task 1: Configure Compose restart policy (`dkr-configure-compose-restart-policy`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-restart-policy
   ```

2. In `$HOME/cdh-labs/restart/compose.yaml`, set `name: cdh-restart` and define service `worker` (`alpine:3.18.5`, `command: ["sleep", "1000"]`, `restart: unless-stopped`).
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate dependent service failure (`dkr-investigate-dependent-service-failure`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-dependent-service-failure
   ```

2. Project `cdh-dep-fail` is running healthy `db` and `api` (`depends_on: {db: {condition: service_healthy}}`).
3. Simulate a `db` healthcheck failure by removing `/tmp/db-ready` inside `db`, wait 4 seconds, and inspect both `db` and `api`.
4. Record `db`'s health status and whether Compose restarted `api` in `$HOME/cdh-labs/dep_failure.txt`:
   ```text
   db_health=<health-status>
   api_restarted_by_compose=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Test healthcheck failure and recovery (`dkr-test-healthcheck-failure-and-recovery`)

1. Start the lab:

   ```bash
   tld start dkr-test-healthcheck-failure-and-recovery
   ```

2. In project `cdh-hc-rec`, service `svc` is currently `unhealthy` because `/tmp/healthy` is missing.
3. Restore `/tmp/healthy` inside `svc`, wait for `State.Health.Status` to transition back to `healthy`, and record `recovered_status=healthy` in `$HOME/cdh-labs/hc_recovery.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

