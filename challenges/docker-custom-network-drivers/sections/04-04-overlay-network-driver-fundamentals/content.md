## Overlay Network Driver Fundamentals

The **`overlay`** driver creates a distributed VXLAN virtual network spanning multiple Docker hosts—enabling containers on different physical or virtual machines to communicate as if they were on the same Layer-2 segment.

---

## 1. Swarm Mode Requirement

Unlike `bridge`, `macvlan`, and `ipvlan`, the `overlay` driver has **`swarm` scope** and requires Docker Swarm mode to be active:

```bash
# Check Swarm state
docker info --format '{{.Swarm.LocalNodeState}}'

# Initialize Swarm on a single node
docker swarm init --advertise-addr 127.0.0.1
```

---

## 2. Creating Attachable Overlay Networks

By default, Swarm overlay networks are only usable by Swarm services (`docker service create`). Pass `--attachable` so standalone `docker run` containers can also join the overlay network:

```bash
docker network create -d overlay --attachable drv-overlay-net
```

---

## Lab Tasks

### Task 1: Inspect overlay network requirements (`dkr-inspect-overlay-network-requirements`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-overlay-network-requirements
   ```

2. Check the local Swarm node state and observe what happens if you attempt to create an overlay network (`test-ovl`) while Swarm is not active.
3. Record the current Swarm state and requirement in `$HOME/drv-labs/overlay_req.txt`:
   ```text
   local_state=<state>
   swarm_required=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Create overlay network (`dkr-create-overlay-network`)

1. Start the lab:

   ```bash
   tld start dkr-create-overlay-network
   ```

2. Initialize Docker Swarm on this node with advertise address `127.0.0.1`.
3. Create an attachable `overlay` network named `drv-overlay-net`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate overlay network configuration (`dkr-investigate-overlay-network-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-overlay-network-configuration
   ```

2. An overlay network `drv-overlay-cfg` exists. Inspect its `Driver`, `Scope`, `Attachable`, and `IPAM.Config[0].Subnet`.
3. Save them to `$HOME/drv-labs/overlay_cfg.txt`:
   ```text
   driver=<driver>
   scope=<scope>
   attachable=<true|false>
   subnet=<subnet>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

