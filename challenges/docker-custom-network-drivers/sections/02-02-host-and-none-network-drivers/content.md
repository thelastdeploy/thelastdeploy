## Host and None Network Drivers

The `host` and `none` drivers represent opposite ends of Docker's network isolation spectrum.

---

## 1. The `host` Driver (`--network host`)

With `--network host`, Docker skips creating a separate network namespace for the container. The container shares the **host's** interfaces, IP addresses, and port space directly:

```bash
docker run -d --name drv-host-web --network host nginx:alpine
```

- **No `-p` needed (or used)**: Any port the container binds (such as `80`) opens directly on the host. Passing `-p` with `--network host` is ignored by Docker with a warning.
- **Port conflicts**: Because the container shares the host's port table, two `--network host` containers cannot bind the same port.

---

## 2. The `none` Driver (`--network none`)

With `--network none`, Docker creates an isolated network namespace with **only** the `lo` (loopback) interface—no `eth0`, no default gateway, and no inbound or outbound network access:

```bash
docker run -d --name isolated --network none alpine:3.18.5 sleep 1000
```

Ideal for offline batch jobs, untrusted code execution, or security-sensitive data processing.

---

## Lab Tasks

### Task 1: Create host network container (`dkr-create-host-network-container`)

1. Start the lab:

   ```bash
   tld start dkr-create-host-network-container
   ```

2. Run a detached `nginx:alpine` container named `drv-host-web` using `--network host`.
3. Verify that `http://localhost:80` responds directly on the host.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate host network port behavior (`dkr-investigate-host-network-port-behavior`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-host-network-port-behavior
   ```

2. Run a detached `alpine:3.18.5` container named `drv-host-nc` using `--network host` executing `nc -lk -p 8095`.
3. Verify `127.0.0.1:8095` is reachable on the host without `-p`, inspect `NetworkSettings.Ports`, and write your findings to `$HOME/drv-labs/host_ports.txt`:
   ```text
   port_mapping_used=<yes|no>
   host_port_reachable=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Run container without network access (`dkr-run-container-without-network-access`)

1. Start the lab:

   ```bash
   tld start dkr-run-container-without-network-access
   ```

2. Run a detached `alpine:3.18.5` container named `drv-isolated` (`sleep 1000`) using `--network none`.
3. Inspect the network interfaces inside `drv-isolated` to confirm only `lo` exists.
4. Validate your solution:

   ```bash
   tld check
   ```

