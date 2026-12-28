## Health-Conditioned Dependencies

Long-syntax `depends_on` lets you specify the exact **condition** a dependency must satisfy before Compose starts the dependent service.

---

## 1. The Three `depends_on` Conditions

| Condition | Waits Until... | Typical Use Case |
| :--- | :--- | :--- |
| `service_started` | Container starts (default) | Loose ordering without readiness check |
| `service_healthy` | Dependency's `healthcheck` passes | Waiting for databases, APIs, brokers |
| `service_completed_successfully` | Dependency exits with code `0` | One-shot init or schema migration jobs |

```yaml
services:
  db:
    image: alpine:3.18.5
    command: ["sh", "-c", "sleep 2 && touch /tmp/db-ready && sleep 1000"]
    healthcheck:
      test: ["CMD", "test", "-f", "/tmp/db-ready"]
      interval: 1s
      retries: 5
  api:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    depends_on:
      db:
        condition: service_healthy
```

---

## Lab Tasks

### Task 1: Wait for service health before starting dependent (`dkr-wait-for-service-health-before-starting-dependent`)

1. Start the lab:

   ```bash
   tld start dkr-wait-for-service-health-before-starting-dependent
   ```

2. In `$HOME/cdh-labs/cond-healthy/compose.yaml`, set `name: cdh-healthy`, define `db` (`alpine:3.18.5`, `command: ["sh", "-c", "sleep 2 && touch /tmp/db-ready && sleep 1000"]` with a `healthcheck` testing `/tmp/db-ready`), and configure `api` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) with `depends_on: {db: {condition: service_healthy}}`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure service_started condition (`dkr-configure-service-started-condition`)

1. Start the lab:

   ```bash
   tld start dkr-configure-service-started-condition
   ```

2. In `$HOME/cdh-labs/cond-started/compose.yaml`, set `name: cdh-started`, define `broker` and `worker` (both `alpine:3.18.5`, `command: ["sleep", "1000"]`), and configure `worker` with long-syntax `depends_on: {broker: {condition: service_started}}`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure service_completed_successfully condition (`dkr-configure-service-completed-successfully-condition`)

1. Start the lab:

   ```bash
   tld start dkr-configure-service-completed-successfully-condition
   ```

2. In `$HOME/cdh-labs/cond-done/compose.yaml`, set `name: cdh-done` with shared volume `shared-vol:/shared`:
   - `init` (`alpine:3.18.5`, `command: ["sh", "-c", "echo done > /shared/init.txt"]`)
   - `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`, `depends_on: {init: {condition: service_completed_successfully}}`)
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Compare Compose dependency conditions (`dkr-compare-compose-dependency-conditions`)

1. Start the lab:

   ```bash
   tld start dkr-compare-compose-dependency-conditions
   ```

2. Map each startup requirement to its exact Compose `condition:` value in `$HOME/cdh-labs/conditions_matrix.txt`:
   ```text
   waits_for_container_start=<condition>
   waits_for_healthcheck=<condition>
   waits_for_exit_zero=<condition>
   ```
3. Validate your solution:

   ```bash
   tld check
   ```

