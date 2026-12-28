## Dependency Diagnostics and Best Practices

When a Compose stack fails on startup or reports `unhealthy`, inspect both container logs and `State.Health.Log` to pinpoint race conditions or broken probe commands.

---

## 1. Inspecting Healthcheck Probe Output

```bash
docker inspect <container-id> --format '{{json .State.Health}}' | jq .
```

The `Log` array shows the exact `ExitCode` and `Output` of the last 5 healthcheck probes—immediately revealing errors like missing binaries (`curl: not found` in minimal `alpine` images where only `wget` is installed).

---

## Lab Tasks

### Task 1: Diagnose Compose readiness race condition (`dkr-diagnose-compose-readiness-race-condition`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-compose-readiness-race-condition
   ```

2. In `$HOME/cdh-labs/race/compose.yaml` (`name: cdh-race`), `web` crashes on startup because it uses short-syntax `depends_on: [db]` while `db` takes 3 seconds to create `/shared/db-up`.
3. Add a `healthcheck` on `db` (`test: ["CMD", "test", "-f", "/shared/db-up"]`, `interval: 1s`, `retries: 10`), update `web` to use `depends_on: {db: {condition: service_healthy}}`, and re-apply in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Debug Compose healthcheck configuration (`dkr-debug-compose-healthcheck-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-debug-compose-healthcheck-configuration
   ```

2. In `$HOME/cdh-labs/hc-bug/compose.yaml` (`name: cdh-hc-bug`), service `web` (`nginx:alpine`) is marked `unhealthy` because its healthcheck invokes `curl`, which is not installed in `nginx:alpine`.
3. Inspect `State.Health` to confirm the error, update the healthcheck in `compose.yaml` to use `wget -qO- http://localhost:80 >/dev/null || exit 1`, and re-apply in detached mode until `web` is `healthy`.
4. Validate your solution:

   ```bash
   tld check
   ```

