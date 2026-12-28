## Named Volumes in Compose

Named volumes declared in `compose.yaml` are created automatically on `docker compose up -d` and can be shared across multiple services in the same project.

---

## 1. Declaring and Sharing Named Volumes

```yaml
name: cs-share

services:
  writer:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    volumes:
      - shared-logs:/logs
  reader:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    volumes:
      - type: volume
        source: shared-logs
        target: /logs
        read_only: true

volumes:
  shared-logs:
```

---

## Lab Tasks

### Task 1: Declare Compose named volume (`dkr-declare-compose-named-volume`)

1. Start the lab:

   ```bash
   tld start dkr-declare-compose-named-volume
   ```

2. In `$HOME/cs-labs/declare/compose.yaml`, set `name: cs-declare`, declare top-level `volumes: {app-data: {}}`, and mount `app-data` at `/var/lib/app` on service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`).
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Mount named volume into Compose service (`dkr-mount-named-volume-into-compose-service`)

1. Start the lab:

   ```bash
   tld start dkr-mount-named-volume-into-compose-service
   ```

2. In `$HOME/cs-labs/mount/compose.yaml`, set `name: cs-mount`, declare `web-content`, and use **long syntax** (`type: volume`, `source: web-content`, `target: /usr/share/nginx/html`) on service `web` (`nginx:alpine`).
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Share named volume between Compose services (`dkr-share-named-volume-between-compose-services`)

1. Start the lab:

   ```bash
   tld start dkr-share-named-volume-between-compose-services
   ```

2. In `$HOME/cs-labs/share/compose.yaml`, set `name: cs-share`, declare `shared-logs`, mount it read-write at `/logs` in `writer` and **read-only** at `/logs` in `reader` (both `alpine:3.18.5`, `command: ["sleep", "1000"]`).
3. Start the project in detached mode and write `log-ok` to `/logs/app.log` from `writer`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Verify Compose data persistence (`dkr-verify-compose-data-persistence`)

1. Start the lab:

   ```bash
   tld start dkr-verify-compose-data-persistence
   ```

2. Project `cs-persist` (`$HOME/cs-labs/persist/compose.yaml`) has `db` running with `/data/rows.txt` containing `persisted-row-1`.
3. Tear down the project without removing volumes, bring it back up in detached mode, and confirm `/data/rows.txt` still contains `persisted-row-1`.
4. Validate your solution:

   ```bash
   tld check
   ```

