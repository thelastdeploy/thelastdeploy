# Image and Container Security Assessment

Before approving an image or container configuration for production, operators audit both **image-level metadata** (such as default `USER` and `ExposedPorts`) and **runtime container flags** (`Privileged`, `CapDrop`, `ReadonlyRootfs`, `SecurityOpt`, `Mounts`).

---

## Auditing Image Metadata

```bash
docker image inspect --format 'User={{.Config.User}}' alpine:3.18.5
```

If `Config.User` is empty (`""`) or `0` / `root`, the container defaults to `root` unless overridden at runtime with `--user` or fixed in the `Dockerfile` with `USER`.

---

## Auditing Running Containers

A single `docker inspect` template can audit multiple security controls across all running containers:

```bash
docker inspect --format '{{.Name}} priv={{.HostConfig.Privileged}} ro={{.HostConfig.ReadonlyRootfs}} user={{.Config.User}}' $(docker ps -q)
```

Red flags to watch for:

- `Privileged=true`
- `NetworkMode=host` or `PidMode=host`
- `/var/run/docker.sock` in `.Mounts`
- `seccomp=unconfined` in `.HostConfig.SecurityOpt`

---

## Lab Tasks

### Task 1: Inspect Image User and Security Metadata (`dkr-inspect-image-user-and-security-metadata`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-image-user-and-security-metadata
   ```
2. Compare `Config.User` between `sec-root-img:1.0` and `sec-nonroot-img:1.0` and record the findings in `$HOME/sec-labs/img-audit/user-audit.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Audit Container Security Configuration (`dkr-audit-container-security-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-audit-container-security-configuration
   ```
2. Audit `sec-audit-target` (`Privileged`, `ReadonlyRootfs`, `CapDrop`, `SecurityOpt`) and write the formatted report to `$HOME/sec-labs/ctr-audit/audit.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Identify Dangerous Container Configurations (`dkr-identify-dangerous-container-configurations`)

1. Start the lab:
   ```bash
   tld start dkr-identify-dangerous-container-configurations
   ```
2. Inspect `sec-chk-1`, `sec-chk-2`, and `sec-chk-3` to identify which containers have dangerous flags (`--privileged` or `--pid=host`) and record their names in `$HOME/sec-labs/danger-id/findings.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Build Docker Security Audit Checklist (`dkr-build-docker-security-audit-checklist`)

1. Start the lab:
   ```bash
   tld start dkr-build-docker-security-audit-checklist
   ```
2. Create an executable audit script `$HOME/sec-labs/checklist/audit.sh` that checks a container name passed as `$1` and exits non-zero if `Privileged=true` or `ReadonlyRootfs=false`, and verify it against `sec-pass` and `sec-fail`.
3. Validate your solution:
   ```bash
   tld check
   ```

