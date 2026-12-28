## Container Connectivity Testing

After publishing a port, verify reachability from the host using HTTP (`curl`) or raw TCP checks (`nc`, `/dev/tcp`, `ss`).

---

## 1. Testing HTTP Services with `curl`

```bash
curl http://127.0.0.1:8082
```

For status codes and headers without downloading large bodies, use `curl --head http://127.0.0.1:8082`.

---

## 2. Testing Raw TCP Port Reachability

For non-HTTP services (databases, Redis, custom TCP workers), test the TCP handshake directly:

```bash
timeout 2 bash -c '</dev/tcp/127.0.0.1/9000' && echo "reachable"
```

---

## 3. Diagnosing an Unpublished Service

If `curl http://localhost:8083` returns `Connection refused`, check `docker ps` or `docker port <container>`. A container running `nginx` without `-p` listens on port `80` inside its namespace, but no host port is forwarding traffic to it.

---

## Lab Tasks

### Task 1: Test container service from host (`dkr-test-container-service-from-host`)

1. Start the lab:

   ```bash
   tld start dkr-test-container-service-from-host
   ```

2. Container `port-http-target` is running and published on host port `8082`.
3. Send an HTTP request to `http://localhost:8082` and save the response body to `$HOME/port-labs/http_response.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Test container port reachability (`dkr-test-container-port-reachability`)

1. Start the lab:

   ```bash
   tld start dkr-test-container-port-reachability
   ```

2. Container `port-tcp-target` is listening on TCP port `9000` (published on `9000:9000`).
3. Test TCP reachability on `127.0.0.1:9000` from the host and record the result in `$HOME/port-labs/tcp_check.txt`:
   ```text
   reachable=<yes|no>
   port=<port>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate unreachable container service (`dkr-investigate-unreachable-container-service`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-unreachable-container-service
   ```

2. Container `port-unpub-web` (`nginx:alpine`) is running, but `curl http://localhost:8083` fails with `Connection refused`.
3. Inspect `port-unpub-web` to see why it is unreachable, then recreate `port-unpub-web` (`nginx:alpine`) so that container port `80` is published on host port `8083`.
4. Verify that `http://localhost:8083` responds over HTTP.
5. Validate your solution:

   ```bash
   tld check
   ```

