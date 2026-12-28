## Port Publishing Troubleshooting

Even when `-p` is specified, published ports can fail due to three classic issues: **wrong container target port**, **service bound to `127.0.0.1` inside the container**, or **host port conflicts**.

---

## 1. Wrong Container Target Port

If Nginx listens on port `80` inside the container, `-p 8084:8080` forwards host port `8084` to container port `8080`—where nothing is listening. Always verify the container's listening port with `docker exec <name> netstat -tuln` or `ss -tuln` and match `-p <host>:<actual-container-port>`.

---

## 2. Container Service Bound to `127.0.0.1` Instead of `0.0.0.0`

When Docker forwards traffic from the host into a container, packets arrive on the container's `eth0` bridge IP—**not** `127.0.0.1`. If an app inside the container binds only to `127.0.0.1:8080`, host connections to the published port will fail even though `curl localhost:8080` works *inside* the container. The app must bind to `0.0.0.0`.

---

## 3. Host Port Conflicts

Only one container (or host process) can bind a given `<host-ip>:<host-port>`. If `port is already allocated` occurs, inspect `docker ps` to see which container holds that port and publish the new container on a free host port.

---

## Lab Tasks

### Task 1: Diagnose container port mapping (`dkr-diagnose-container-port-mapping`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-container-port-mapping
   ```

2. Container `port-wrong-map` (`nginx:alpine`) is running, but `curl http://localhost:8084` fails.
3. Inspect `port-wrong-map` to spot the wrong container target port, recreate `port-wrong-map` (`nginx:alpine`) publishing container port `80` on host port `8084`, and confirm that `http://localhost:8084` responds over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Fix container service binding issues (`dkr-fix-container-service-binding-issues`)

1. Start the lab:

   ```bash
   tld start dkr-fix-container-service-binding-issues
   ```

2. Container `port-loopback-svc` (`alpine:3.18.5`) publishes `-p 8086:8080`, but its `nc` server is bound to `127.0.0.1:8080` inside the container, so host connections to `127.0.0.1:8086` fail.
3. Recreate `port-loopback-svc` (`alpine:3.18.5`) publishing host port `8086` to container port `8080` and running `nc -lk -p 8080 -s 0.0.0.0` so it listens on all container interfaces.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate host port conflicts (`dkr-investigate-host-port-conflicts`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-host-port-conflicts
   ```

2. Container `port-conflict-holder` is already using host port `8087`.
3. Leave `port-conflict-holder` running on `8087`, and start a second `nginx:alpine` container named `port-app-2` publishing container port `80` on host port `8089`.
4. Validate your solution:

   ```bash
   tld check
   ```

