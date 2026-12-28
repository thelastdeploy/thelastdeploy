## Container Names and Network Aliases

On a user-defined network, every container is reachable by its **container name** (`--name`). You can also assign one or more **network-scoped aliases** (`--network-alias`) so clients can reach a logical service name regardless of the container's instance name.

---

## 1. Network-Scoped Aliases (`--network-alias`)

```bash
docker run -d --name dns-backend-1 \
  --network dns-alias-net \
  --network-alias api-service \
  nginx:alpine
```

- Multiple containers on the same network can share the same alias (for example, `api-service`), and Docker's embedded DNS will return all matching IPs in round-robin order.
- An alias applies **only** to the specific network where it was configured. If a container joins a second network, it does not automatically carry aliases from the first network unless specified on `docker network connect --alias ...`.

---

## Lab Tasks

### Task 1: Resolve containers by name (`dkr-resolve-containers-by-name`)

1. Start the lab:

   ```bash
   tld start dkr-resolve-containers-by-name
   ```

2. Create a user-defined bridge network `dns-app-net`.
3. Run `dns-redis` (`alpine:3.18.5 nc -lk -p 6379`) and `dns-worker` (`alpine:3.18.5 sleep 1000`) both attached to `dns-app-net`.
4. Verify that `dns-worker` can resolve and connect to `dns-redis` on TCP port `6379`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure network-scoped aliases (`dkr-configure-network-scoped-aliases`)

1. Start the lab:

   ```bash
   tld start dkr-configure-network-scoped-aliases
   ```

2. Network `dns-alias-net` and caller container `dns-caller` already exist.
3. Run a detached `nginx:alpine` container named `dns-backend-1` on `dns-alias-net` with `--network-alias api-service`.
4. Verify that `dns-caller` can reach `http://api-service` over HTTP.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate alias resolution across networks (`dkr-investigate-alias-resolution-across-networks`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-alias-resolution-across-networks
   ```

2. `dns-multi-svc` has alias `public-api` on `dns-front-net` and alias `internal-api` on `dns-back-net`. Container `dns-front-client` is attached only to `dns-front-net`.
3. Test whether `public-api` and `internal-api` resolve from inside `dns-front-client`, and record the results in `$HOME/dns-labs/alias_scope.txt`:
   ```text
   front_resolves_public=<yes|no>
   front_resolves_internal=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

