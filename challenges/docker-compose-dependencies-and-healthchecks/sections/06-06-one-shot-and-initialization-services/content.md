## One-Shot and Initialization Services

Database schema migrations, seeders, and config generators are **one-shot tasks** that run to completion and exit (`0`). Combining `service_healthy` with `service_completed_successfully` chains initialization cleanly:

```text
db (service_healthy) ---> migrator (service_completed_successfully) ---> app
```

---

## 1. Chaining `db` -> `migrator` -> `app`

```yaml
services:
  db:
    image: alpine:3.18.5
    command: ["sh", "-c", "touch /tmp/ok && sleep 1000"]
    healthcheck:
      test: ["CMD", "test", "-f", "/tmp/ok"]
      interval: 1s
      retries: 5
  migrator:
    image: alpine:3.18.5
    command: ["sh", "-c", "echo v2 > /data/schema.txt"]
    volumes: [mig-data:/data]
    depends_on:
      db:
        condition: service_healthy
  app:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    volumes: [mig-data:/data]
    depends_on:
      migrator:
        condition: service_completed_successfully
```

Note that `migrator` should keep `restart: "no"` (the default) so it does not loop forever after succeeding.

---

## Lab Tasks

### Task 1: Configure Compose migration service (`dkr-configure-compose-migration-service`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-migration-service
   ```

2. In `$HOME/cdh-labs/migrate/compose.yaml`, set `name: cdh-migrate` with shared volume `mig-data:/data` and chain:
   - `db` (`alpine:3.18.5`, `command: ["sh", "-c", "touch /tmp/ok && sleep 1000"]` with healthcheck testing `/tmp/ok`)
   - `migrator` (`alpine:3.18.5`, `command: ["sh", "-c", "echo v2 > /data/schema.txt"]`, `depends_on: {db: {condition: service_healthy}}`)
   - `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`, `depends_on: {migrator: {condition: service_completed_successfully}}`)
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Run initialization before application startup (`dkr-run-initialization-before-application-startup`)

1. Start the lab:

   ```bash
   tld start dkr-run-initialization-before-application-startup
   ```

2. In `$HOME/cdh-labs/init-run/compose.yaml`, set `name: cdh-init-run` with shared volume `cfg-vol:/cfg`:
   - `seed-config` (`alpine:3.18.5`, `command: ["sh", "-c", "echo config=loaded > /cfg/app.conf"]`)
   - `server` (`alpine:3.18.5`, `command: ["sleep", "1000"]`, `depends_on: {seed-config: {condition: service_completed_successfully}}`)
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

