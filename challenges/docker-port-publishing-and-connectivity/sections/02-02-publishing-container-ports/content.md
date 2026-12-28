## Publishing Container Ports

The `-p` (`--publish`) flag follows `<host-port>:<container-port>` order—think **outside:inside**.

---

## 1. Mapping Host Ports to Container Ports

```bash
# Host port 8080 -> Container port 80
docker run -d --name web -p 8080:80 nginx:alpine
```

You can map multiple ports on the same container by passing `-p` multiple times:

```bash
docker run -d --name multi -p 8081:80 -p 8443:443 alpine:3.18.5 sleep 1000
```

---

## Lab Tasks

### Task 1: Publish container port (`dkr-publish-container-port`)

1. Start the lab:

   ```bash
   tld start dkr-publish-container-port
   ```

2. Run a detached `nginx:alpine` container named `port-web-80` publishing host port `8080` to container port `80`.
3. Verify that `http://localhost:8080` responds over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Map host and container ports (`dkr-map-host-and-container-ports`)

1. Start the lab:

   ```bash
   tld start dkr-map-host-and-container-ports
   ```

2. Run a detached `nginx:alpine` container named `port-mapped-web` mapping host port `9090` to container port `80`.
3. Verify that `http://localhost:9090` responds over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Publish multiple container ports (`dkr-publish-multiple-container-ports`)

1. Start the lab:

   ```bash
   tld start dkr-publish-multiple-container-ports
   ```

2. Run a detached `alpine:3.18.5` container named `port-multi-svc` (`sleep 1000`) publishing both `8081:80` and `8443:443`.
3. Validate your solution:

   ```bash
   tld check
   ```

