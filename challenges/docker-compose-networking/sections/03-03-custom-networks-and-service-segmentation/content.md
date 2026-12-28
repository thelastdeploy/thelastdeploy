## Custom Networks and Service Segmentation

In production Compose topologies, placing every service on `<project>_default` violates least privilege—a compromised frontend proxy shouldn't be able to connect directly to the database. Declaring custom networks lets you segment services into tiers (e.g., `frontend-net` and `backend-net`).

---

## 1. Declaring and Assigning Custom Networks

```yaml
name: cn-segment

services:
  proxy:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    networks:
      - frontend-net
  api:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    networks:
      - frontend-net
      - backend-net
  db:
    image: alpine:3.18.5
    command: ["nc", "-lk", "-p", "5432"]
    networks:
      - backend-net

networks:
  frontend-net:
    driver: bridge
  backend-net:
    driver: bridge
```

Here, `proxy` can talk to `api`, `api` can talk to both `proxy` and `db`, and `proxy` **cannot** resolve or reach `db`.

---

## Lab Tasks

### Task 1: Define custom Compose network (`dkr-define-custom-compose-network`)

1. Start the lab:

   ```bash
   tld start dkr-define-custom-compose-network
   ```

2. In `$HOME/cn-labs/custom/compose.yaml`, set `name: cn-custom`, declare top-level `networks: {app-net: {driver: bridge}}`, and attach service `web` (`nginx:alpine`) to `app-net`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Segment Compose services across networks (`dkr-segment-compose-services-across-networks`)

1. Start the lab:

   ```bash
   tld start dkr-segment-compose-services-across-networks
   ```

2. In `$HOME/cn-labs/segment/compose.yaml`, set `name: cn-segment` with two networks (`frontend-net`, `backend-net`):
   - `proxy` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) on `frontend-net` only
   - `db` (`alpine:3.18.5`, `command: ["nc", "-lk", "-p", "5432"]`) on `backend-net` only
3. Start the project in detached mode and verify `proxy` cannot reach `db:5432`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Connect service to multiple Compose networks (`dkr-connect-service-to-multiple-compose-networks`)

1. Start the lab:

   ```bash
   tld start dkr-connect-service-to-multiple-compose-networks
   ```

2. `$HOME/cn-labs/multi/compose.yaml` (`name: cn-multi`) has `proxy` on `frontend-net`, `db` on `backend-net`, and `api` currently only on `frontend-net`.
3. Update `compose.yaml` so `api` is attached to **both** `frontend-net` and `backend-net`, then start the project in detached mode.
4. Verify that `api` can reach `db:5432` while `proxy` remains isolated from `db`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Verify Compose network isolation (`dkr-verify-compose-network-isolation`)

1. Start the lab:

   ```bash
   tld start dkr-verify-compose-network-isolation
   ```

2. Project `cn-iso` is running `web` on `public-net` and `vault` (`nc -lk -p 8080`) on `private-net`.
3. Test whether `web` in project `cn-iso` can reach `vault:8080` and record the result in `$HOME/cn-labs/isolation_check.txt`:
   ```text
   web_reaches_vault=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

