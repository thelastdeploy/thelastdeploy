## Network Driver Troubleshooting

Custom network drivers fail in predictable ways: port collisions on `--network host`, invalid parent interface names or conflicting drivers on `macvlan`, and missing Swarm initialization for `overlay`.

---

## 1. Common Failure Patterns

1. **Host network port collisions**: A container using `--network host` binds directly to the host's port `80`, blocking any other host-networked or `-p 80:80` container from using port `80`.
2. **`macvlan` parent interface errors**: Specifying a non-existent parent interface (`-o parent=eth99`) or attaching both `macvlan` and `ipvlan` to the same parent fails immediately.
3. **`overlay` unavailable**: Attempting `docker network create -d overlay` on a standalone Docker node fails until `docker swarm init` is run.

---

## Lab Tasks

### Task 1: Diagnose host network configuration (`dkr-diagnose-host-network-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-host-network-configuration
   ```

2. `drv-host-conflict` (`nginx:alpine`) is running with `--network host`, occupying port `80` on the host.
3. Keep `drv-host-conflict` running, and start a second `nginx:alpine` container named `drv-bridge-web` on the `bridge` network publishing host port `8096` to container port `80` so both serve HTTP without conflicting on port `80`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate macvlan network issues (`dkr-investigate-macvlan-network-issues`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-macvlan-network-issues
   ```

2. A failed setup note at `$HOME/drv-labs/macvlan_issue.txt` attempted `-o parent=eth99`, which does not exist on this host.
3. Inspect the host network interfaces, then create `drv-mac-fixed` using the `macvlan` driver, subnet `192.168.70.0/24`, and the valid parent interface (`eth0`).
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Diagnose overlay network availability (`dkr-diagnose-overlay-network-availability`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-overlay-network-availability
   ```

2. Creating an overlay network currently fails because Swarm mode is inactive.
3. Initialize Swarm with advertise address `127.0.0.1` and create an attachable overlay network named `drv-fixed-overlay`.
4. Validate your solution:

   ```bash
   tld check
   ```

