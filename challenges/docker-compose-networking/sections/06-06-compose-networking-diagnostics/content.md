## Compose Networking Diagnostics

When services in a Compose stack cannot reach each other, follow a structured diagnostic workflow:

1. **Validate the Compose file** (`docker compose config --quiet`) to catch undefined network names or typos.
2. **Inspect network memberships** (`docker compose ps` + `docker inspect`) to confirm both services share a network.
3. **Verify external network references** (`external: true` without a `<project>_` prefix) when connecting across separate Compose projects.

---

## Lab Tasks

### Task 1: Diagnose Compose service connectivity (`dkr-diagnose-compose-service-connectivity`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-compose-service-connectivity
   ```

2. In project `cn-diag-conn` (`$HOME/cn-labs/diag-conn/compose.yaml`), `web` is on `front-net` and `db` (`nc -lk -p 5432`) is on `back-net`, so `web` cannot reach `db:5432`.
3. Update `compose.yaml` so `web` is also attached to `back-net` and re-apply in detached mode.
4. Verify that `web` in `cn-diag-conn` can reach `db` on TCP port `5432`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate Compose network configuration errors (`dkr-investigate-compose-network-configuration-errors`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-compose-network-configuration-errors
   ```

2. `$HOME/cn-labs/diag-err/compose.yaml` (`name: cn-diag-err`) fails validation because `app` references `app-network` while top-level `networks:` defines `app-netwrok` (typo).
3. Fix the network name in `compose.yaml`, validate the configuration quietly, and start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Debug cross-project network communication (`dkr-debug-cross-project-network-communication`)

1. Start the lab:

   ```bash
   tld start dkr-debug-cross-project-network-communication
   ```

2. Project `cn-p1` runs `api` (`nginx:alpine`) on external network `cn-cross-bus`. Project `cn-p2` (`$HOME/cn-labs/cross-p2/compose.yaml`) runs `worker`, which currently cannot reach `http://api` because it is using `cn-p2`'s default network instead of external `cn-cross-bus`.
3. Update `$HOME/cn-labs/cross-p2/compose.yaml` to attach `worker` to the external `cn-cross-bus` network, re-apply in detached mode, and confirm `worker` in `cn-p2` can reach `http://api` over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

