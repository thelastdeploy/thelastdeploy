# Production Networking and Exposure

In local development, it is common to publish ports for every service—database, cache, API, and frontend—directly on `0.0.0.0`. In production, only your **edge service** (reverse proxy / ingress) should publish ports externally, while backend services and databases remain on isolated internal networks.

---

## Isolating Internal Services (`internal: true`)

Marking a Compose network `internal: true` blocks outbound internet access and external ingress on that network while still allowing container-to-container communication between members:

```yaml
services:
  proxy:
    image: nginx:alpine
    ports:
      - "127.0.0.1:8102:80"
    networks:
      - edge
      - backend_internal

  api:
    image: nginx:alpine
    networks:
      - backend_internal

networks:
  edge:
  backend_internal:
    internal: true
```

In this topology:

- `proxy` sits on both `edge` and `backend_internal`, forwarding requests to `http://api:80`.
- `api` sits **only** on `backend_internal`, publishes **no** host ports, and has no direct route to the external internet.

---

## Restricting Host Interface Exposure

Even for published ports, avoid exposing administrative or internal-only endpoints on all interfaces (`0.0.0.0`). Bind them explicitly to loopback (`127.0.0.1:8103:80`) when only local host/tunnel access is intended.

---

## Lab Tasks

### Task 1: Isolate Production Compose Internal Services (`dkr-isolate-production-compose-internal-services`)

1. Start the lab:
   ```bash
   tld start dkr-isolate-production-compose-internal-services
   ```
2. Update `$HOME/cpd-labs/isolate-net/compose.yaml` to create an `internal: true` network `app_internal`, attach `db` exclusively to `app_internal`, and verify `proxy` can reach `api` while `db` has no external network.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Production Edge Service (`dkr-configure-production-edge-service`)

1. Start the lab:
   ```bash
   tld start dkr-configure-production-edge-service
   ```
2. Configure the `edge` `nginx:alpine` reverse proxy in `$HOME/cpd-labs/edge-proxy` to forward `/` to `http://backend:80` on the internal network, expose port `8102:80`, and verify `http://localhost:8102/` returns `backend-prod-ok`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Restrict Production Service Port Exposure (`dkr-restrict-production-service-port-exposure`)

1. Start the lab:
   ```bash
   tld start dkr-restrict-production-service-port-exposure
   ```
2. Remove the exposed host port from `internal-admin` and bind `metrics` strictly to `127.0.0.1:8103:80` in `$HOME/cpd-labs/restrict-ports/compose.yaml`, then recreate the stack.
3. Validate your solution:
   ```bash
   tld check
   ```

