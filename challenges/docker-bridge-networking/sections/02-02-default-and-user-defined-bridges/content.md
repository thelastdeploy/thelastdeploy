## Default and User-Defined Bridges

Docker ships with a built-in network named `bridge` (`docker0`), but in real workloads you should always create **user-defined** bridge networks.

---

## 1. Default `bridge` vs. User-Defined Bridge

| Feature | Default `bridge` (`docker0`) | User-Defined Bridge |
| :--- | :--- | :--- |
| Automatic DNS by container name | **No** (IPs only) | **Yes** (`127.0.0.11`) |
| Network isolation | Shared by all unconfigured containers | Isolated per network |
| Live attach/detach (`connect`/`disconnect`) | Limited | Supported dynamically |
| Custom subnet / IPAM | Requires daemon.json | Configured per `docker network create` |

---

## 2. Inspecting and Creating Bridge Networks

```bash
docker network inspect bridge
docker network create --driver bridge --label tier=app br-app-net
```

---

## Lab Tasks

### Task 1: Inspect default bridge network (`dkr-inspect-default-bridge-network`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-default-bridge-network
   ```

2. Inspect the default `bridge` network to find its `Driver`, `IPAM.Config[0].Subnet`, and host bridge interface name (`Options["com.docker.network.bridge.name"]`).
3. Write them to `$HOME/br-labs/default_bridge.txt`:
   ```text
   driver=<driver>
   subnet=<subnet>
   iface=<interface-name>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Create user-defined bridge (`dkr-create-user-defined-bridge`)

1. Start the lab:

   ```bash
   tld start dkr-create-user-defined-bridge
   ```

2. Create a user-defined bridge network named `br-app-net` with label `tier=app`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Compare default and user-defined bridges (`dkr-compare-default-and-user-defined-bridges`)

1. Start the lab:

   ```bash
   tld start dkr-compare-default-and-user-defined-bridges
   ```

2. `br-def-1` and `br-def-2` are on the default `bridge` network; `br-usr-1` and `br-usr-2` are on the user-defined `br-user-net`.
3. Test container-name ping resolution from `br-def-1` to `br-def-2` and from `br-usr-1` to `br-usr-2`.
4. Record whether container-name DNS resolution works on each in `$HOME/br-labs/bridge_compare.txt`:
   ```text
   default_dns=<yes|no>
   user_defined_dns=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

