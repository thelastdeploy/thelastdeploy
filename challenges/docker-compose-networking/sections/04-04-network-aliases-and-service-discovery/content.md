## Network Aliases and Service Discovery

In Compose, a service is always reachable by its **service name** on any network it belongs to. You can also assign **network-scoped aliases** under `services.<svc>.networks.<net>.aliases`.

---

## 1. Configuring Network-Scoped Aliases

```yaml
services:
  backend:
    image: nginx:alpine
    networks:
      service-net:
        aliases:
          - payments-api
```

Aliases are scoped to the specific network under which they are defined—services on a different network cannot resolve `payments-api`.

---

## Lab Tasks

### Task 1: Configure Compose network aliases (`dkr-configure-compose-network-aliases`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-network-aliases
   ```

2. In `$HOME/cn-labs/aliases/compose.yaml`, set `name: cn-aliases`, define network `service-net`, and attach:
   - `backend` (`nginx:alpine`) on `service-net` with `aliases: [payments-api]`
   - `caller` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) on `service-net`
3. Start the project in detached mode and verify that `caller` can reach `http://payments-api` over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Resolve Compose services by name (`dkr-resolve-compose-services-by-name`)

1. Start the lab:

   ```bash
   tld start dkr-resolve-compose-services-by-name
   ```

2. From `$HOME/cn-labs/resolve`, start `compose.yaml` (`cache` and `app` on `app-net`) in detached mode.
3. Verify from `app` that `cache` resolves by name and TCP port `6379` is reachable, then write your findings to `$HOME/cn-labs/resolve_check.txt`:
   ```text
   service_name_resolved=<yes|no>
   port_6379_reachable=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate aliases across Compose networks (`dkr-investigate-aliases-across-compose-networks`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-aliases-across-compose-networks
   ```

2. In project `cn-ascope`, `gateway` has alias `public-gw` on `edge-net` and `internal-gw` on `core-net`, while `edge-client` is only on `edge-net`.
3. Test resolving `public-gw` and `internal-gw` from `edge-client` and record the results in `$HOME/cn-labs/alias_scope.txt`:
   ```text
   edge_resolves_public_gw=<yes|no>
   edge_resolves_internal_gw=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

