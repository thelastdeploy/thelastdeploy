## Port Binding and Exposure Controls

By default, `-p 8080:80` binds to `0.0.0.0` (all host network interfaces), exposing the port externally. In production, you often restrict published ports to `127.0.0.1` (behind a reverse proxy) or let Docker assign an ephemeral host port.

---

## 1. Binding to a Specific Host Interface

Prefix `-p` with the host IP address:

```bash
docker run -d --name local-web -p 127.0.0.1:8085:80 nginx:alpine
```

Now only local processes (or a reverse proxy on the same host) can reach port `8085`.

---

## 2. Random Ephemeral Ports (`-P`) and `docker port`

`docker run -d -P nginx:alpine` publishes every port declared with `EXPOSE` in the image to a random unused host port. Use `docker port` to discover which host port was assigned:

```bash
docker port my-app 80
# Example: 0.0.0.0:32768
```

---

## Lab Tasks

### Task 1: Bind published port to specific interface (`dkr-bind-published-port-to-specific-interface`)

1. Start the lab:

   ```bash
   tld start dkr-bind-published-port-to-specific-interface
   ```

2. Run a detached `nginx:alpine` container named `port-local-only` binding container port `80` **only** to `127.0.0.1:8085`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Publish container port on random host port (`dkr-publish-container-port-on-random-host-port`)

1. Start the lab:

   ```bash
   tld start dkr-publish-container-port-on-random-host-port
   ```

2. Run a detached `nginx:alpine` container named `port-ephemeral-web` using `-P` (`--publish-all`).
3. Inspect the assigned host port for container port `80` and save **only the port number** (e.g., `32768`) to `$HOME/port-labs/random_port.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Inspect published container ports (`dkr-inspect-published-container-ports`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-published-container-ports
   ```

2. Container `port-inspect-target` is running. Determine its `HostIp`, `HostPort`, and container port.
3. Save them to `$HOME/port-labs/port_map.txt`:
   ```text
   host_ip=<ip>
   host_port=<port>
   container_port=<port/proto>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

