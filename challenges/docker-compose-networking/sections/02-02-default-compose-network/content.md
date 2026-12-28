## Default Compose Network

When a `compose.yaml` defines services without a `networks:` section, Compose creates `<project>_default` using the `bridge` driver.

---

## 1. Service-to-Service Communication

Every service on `<project>_default` can reach any other service in the same project using its **service name** (e.g., `http://web`).

---

## Lab Tasks

### Task 1: Inspect default Compose network (`dkr-inspect-default-compose-network`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-default-compose-network
   ```

2. From `$HOME/cn-labs/default`, start `compose.yaml` (`name: cn-def-app`) in detached mode.
3. Inspect the auto-created network `cn-def-app_default` and record its name and driver in `$HOME/cn-labs/default_net.txt`:
   ```text
   network_name=<network-name>
   driver=<driver>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Test service communication in Compose (`dkr-test-service-communication-in-compose`)

1. Start the lab:

   ```bash
   tld start dkr-test-service-communication-in-compose
   ```

2. From `$HOME/cn-labs/comm`, start `compose.yaml` (`web` and `client`) in detached mode.
3. Verify that `client` can reach `http://web` over HTTP and write `status=reachable` to `$HOME/cn-labs/comm_check.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate Compose service network membership (`dkr-investigate-compose-service-network-membership`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-compose-service-network-membership
   ```

2. Project `cn-member` is running `api` and `worker` with no explicit `networks:` block.
3. Inspect both containers' `NetworkSettings.Networks` and record their shared network in `$HOME/cn-labs/membership.txt`:
   ```text
   shared_network=<network-name>
   both_attached=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

