## Container Communication on Bridge Networks

User-defined bridge networks let containers discover each other by **container name** without exposing any ports to the host. You can also attach or detach running containers dynamically without restarting them.

---

## 1. Service Discovery by Container Name

```bash
docker network create br-mesh
docker run -d --name br-api --network br-mesh nginx:alpine
docker run -d --name br-client --network br-mesh alpine:3.18.5 sleep 1000
docker exec br-client wget -qO- http://br-api
```

---

## 2. Dynamic `connect` and `disconnect`

A running container can be joined to or removed from a user-defined bridge at any time:

```bash
docker network connect br-target-net br-standalone
docker network disconnect br-old-net br-migrating
```

---

## 3. Network Isolation Between Separate Bridges

Containers on `br-net-a` cannot communicate with containers on `br-net-b` unless a container is explicitly connected to both networks (acting as a dual-homed bridge).

---

## Lab Tasks

### Task 1: Connect containers through bridge network (`dkr-connect-containers-through-bridge-network`)

1. Start the lab:

   ```bash
   tld start dkr-connect-containers-through-bridge-network
   ```

2. Create a bridge network named `br-mesh`.
3. Run `br-api` (`nginx:alpine`) and `br-client` (`alpine:3.18.5 sleep 1000`) both attached to `br-mesh`.
4. Verify that `br-client` can reach `http://br-api` over HTTP.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Attach running container to bridge (`dkr-attach-running-container-to-bridge`)

1. Start the lab:

   ```bash
   tld start dkr-attach-running-container-to-bridge
   ```

2. `br-backend` (`nginx:alpine`) is running on `br-target-net`, while `br-standalone` is running on the default `bridge`.
3. Attach the running `br-standalone` container to `br-target-net`, and confirm that `br-standalone` can reach `http://br-backend` over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Disconnect container from bridge (`dkr-disconnect-container-from-bridge`)

1. Start the lab:

   ```bash
   tld start dkr-disconnect-container-from-bridge
   ```

2. Container `br-migrating` is currently attached to both `br-old-net` and `br-new-net`.
3. Disconnect `br-migrating` from `br-old-net`, keeping it connected to `br-new-net`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Investigate bridge container isolation (`dkr-investigate-bridge-container-isolation`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-bridge-container-isolation
   ```

2. `br-svc-a` is on `br-net-a` and `br-svc-b` is on `br-net-b`.
3. Test connectivity from `br-svc-a` to `br-svc-b` and record the result in `$HOME/br-labs/isolation.txt`:
   ```text
   cross_bridge_reachable=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

