# Network and Secret Exposure Hardening

Limiting a container's network reachability and protecting runtime secrets prevents compromised containers from pivoting across networks or leaking credentials.

---

## Network Exposure Minimization

- **Offline jobs / batch processors:** Run with `--network=none` so the container has only a loopback (`lo`) interface and zero external connectivity.
- **Internal services:** Attach to an `--internal` bridge network and avoid publishing ports unless external ingress is required.
- **Loopback-only host ports:** Bind local-only ports to `127.0.0.1:<host>:<container>` rather than `0.0.0.0`.

---

## Protecting Runtime Secrets

Avoid passing passwords or tokens with `-e SECRET=...` (`environment:`), which exposes them in `docker inspect`. Instead, mount secret files read-only into `/run/secrets/` (`--mount type=bind,...,readonly` or Compose `secrets:`).

---

## Lab Tasks

### Task 1: Minimize Container Network Exposure (`dkr-minimize-container-network-exposure`)

1. Start the lab:
   ```bash
   tld start dkr-minimize-container-network-exposure
   ```
2. Launch `hrd-offline-worker` from `alpine:3.18.5` with `--network=none` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Restrict Container Port Publishing (`dkr-restrict-container-port-publishing`)

1. Start the lab:
   ```bash
   tld start dkr-restrict-container-port-publishing
   ```
2. Recreate `hrd-port-app` (`nginx:alpine`) so port `80` is bound strictly to `127.0.0.1:8130:80` instead of `0.0.0.0:8130`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Avoid Secrets in Container Environment (`dkr-avoid-secrets-in-container-environment`)

1. Start the lab:
   ```bash
   tld start dkr-avoid-secrets-in-container-environment
   ```
2. Replace `hrd-env-secret` (which passes `API_TOKEN` via `-e`) with a container mounting `$HOME/hrd-labs/env-sec/api_token.txt:/run/secrets/api_token:ro` without `API_TOKEN` in `environment`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Review Container Secret Mounts (`dkr-review-container-secret-mounts`)

1. Start the lab:
   ```bash
   tld start dkr-review-container-secret-mounts
   ```
2. Inspect `hrd-sec-mnt` to verify its secret mount at `/run/secrets/db_key` is read-only (`RW=false`) and record `ro=true` in `$HOME/hrd-labs/sec-mnt/mount-review.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

