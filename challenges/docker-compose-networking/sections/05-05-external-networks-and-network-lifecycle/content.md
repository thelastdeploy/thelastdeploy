## External Networks and Network Lifecycle

When multiple independent Compose projects (or standalone containers) need to communicate, you can connect them to a shared **external network** or control the exact Docker network name with `name:`.

---

## 1. Using Pre-Existing External Networks (`external: true`)

```yaml
services:
  worker:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    networks:
      - shared-backbone

networks:
  shared-backbone:
    external: true
```

With `external: true`, Compose expects `shared-backbone` to already exist (`docker network create shared-backbone`) and will **not** delete it on `docker compose down`.

---

## 2. Explicit Network Names (`name:`)

To create a managed network without the `<project>_` prefix, set `name:` under the network definition:

```yaml
networks:
  bus:
    name: custom-company-bus
```

---

## Lab Tasks

### Task 1: Connect Compose project to external network (`dkr-connect-compose-project-to-external-network`)

1. Start the lab:

   ```bash
   tld start dkr-connect-compose-project-to-external-network
   ```

2. External Docker network `shared-backbone` already exists on the host.
3. In `$HOME/cn-labs/ext/compose.yaml`, set `name: cn-ext`, declare `shared-backbone` with `external: true`, and attach service `worker` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) to `shared-backbone`.
4. Start the project in detached mode.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure Compose network names and lifecycle (`dkr-configure-compose-network-names-and-lifecycle`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-network-names-and-lifecycle
   ```

2. In `$HOME/cn-labs/named/compose.yaml`, set `name: cn-named`, declare top-level network `bus` with explicit `name: custom-company-bus`, and attach service `node` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) to `bus`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate network reuse across Compose projects (`dkr-investigate-network-reuse-across-compose-projects`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-network-reuse-across-compose-projects
   ```

2. External network `cn-shared-bus` exists, and Project A (`cn-proj-a`) is running service `backend` (`nginx:alpine`) on `cn-shared-bus`.
3. In `$HOME/cn-labs/proj-b/compose.yaml`, create Project B (`name: cn-proj-b`) with service `client` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) attached to external network `cn-shared-bus`.
4. Start Project B in detached mode and verify that `client` in `cn-proj-b` can reach `http://backend` over HTTP.
5. Validate your solution:

   ```bash
   tld check
   ```

