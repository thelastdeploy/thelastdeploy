# Rootless Networking and Storage

Running without host-root privileges changes two core subsystems: **networking** and **volume/bind-mount ownership**.

---

## Port Publishing and Userspace Networking

- **Privileged ports (`< 1024`):** By default, Linux prevents unprivileged users from binding ports below `1024` (such as `80` or `443`). Rootless containers therefore publish high ports (e.g., `-p 8080:80`) unless `net.ipv4.ip_unprivileged_port_start=0` or `CAP_NET_BIND_SERVICE` is explicitly granted to `rootlesskit`.
- **Userspace network stack:** Because unprivileged users cannot create host-level `veth` pairs in the root network namespace, Rootless Docker uses `rootlesskit` + `slirp4netns` (or `pasta`), which introduces minor NAT/MTU overhead and means `--network=host` shares `rootlesskit`'s network namespace rather than the host's root namespace.

---

## Volume and Bind-Mount Permissions

Inside a rootless or `userns-remap` container, `UID 0` (`root`) maps to the **unprivileged host user** (e.g., `1000` or `100000`).

- Files created by container `root` on a bind mount are owned on the host by that mapped UID (`1000` or `100000`), not host `root`.
- Conversely, a host directory owned by `root:root` with mode `0700` is **unreadable** inside a remapped/rootless container even by container `UID 0`.

---

## Lab Tasks

### Task 1: Investigate Rootless Port Publishing (`dkr-investigate-rootless-port-publishing`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-rootless-port-publishing
   ```
2. Inspect `net.ipv4.ip_unprivileged_port_start` via `sysctl` and update `$HOME/rl-labs/ports/compose.yaml` so `web` publishes unprivileged port `8110:80` instead of `80:80`, then start it.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect Rootless Networking Behavior (`dkr-inspect-rootless-networking-behavior`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-rootless-networking-behavior
   ```
2. Inspect the container network bridge/interface inside a running `alpine:3.18.5` container (`ip addr` / `ip route`) and record the default gateway IP in `$HOME/rl-labs/net-behavior/gateway.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Rootless Volume Permissions (`dkr-investigate-rootless-volume-permissions`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-rootless-volume-permissions
   ```
2. Run a container with `--user 1000:1000` writing to a bind-mounted host directory `$HOME/rl-labs/vol-perms/data` and verify the created file is owned by `1000:1000` on the host.
3. Validate your solution:
   ```bash
   tld check
   ```

