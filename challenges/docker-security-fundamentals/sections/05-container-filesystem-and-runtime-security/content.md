# Container Filesystem and Runtime Security

Runtime hardening reduces what an attacker can tamper with or exhaust inside a compromised container.

---

## Read-Only Root Filesystem (`--read-only`)

Most applications never need to modify `/usr`, `/etc`, or `/bin` at runtime. Mounting the container root filesystem read-only prevents persistence of webshells or modified binaries:

```bash
docker run -d --name ro-app \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=16m \
  alpine:3.18.5 sleep infinity
```

- Writes to `/` or `/etc` fail immediately with `Read-only file system`.
- Ephemeral scratch directories like `/tmp` are explicitly provided via `--tmpfs` with `noexec,nosuid`.

---

## Device and Resource Restrictions

1. **Avoid `--device` and `--privileged`:** Unless a workload explicitly needs a hardware device (and even then, pass `--device /dev/null` or `--device-cgroup-rule` rather than `--privileged`).
2. **Prevent fork bombs and resource exhaustion:**
   ```bash
   docker run -d --name bounded-app \
     --pids-limit=64 \
     --memory=64m \
     --cpus=0.5 \
     alpine:3.18.5 sleep infinity
   ```

---

## Lab Tasks

### Task 1: Run Container with Read-Only Root Filesystem (`dkr-run-container-with-read-only-root-filesystem`)

1. Start the lab:
   ```bash
   tld start dkr-run-container-with-read-only-root-filesystem
   ```
2. Run a container named `sec-ro-fs` from `alpine:3.18.5` with `--read-only` and `--tmpfs /tmp:rw,noexec,nosuid` (`sleep infinity`), and verify writes to `/etc` fail while `/tmp` is writable.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Restrict Container Device Access (`dkr-restrict-container-device-access`)

1. Start the lab:
   ```bash
   tld start dkr-restrict-container-device-access
   ```
2. Inspect `sec-dev-risky` to verify which extra host devices are attached, and replace `sec-dev-risky` with a clean container without `--device` or `--privileged`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Restrict Container Host Resource Access (`dkr-restrict-container-host-resource-access`)

1. Start the lab:
   ```bash
   tld start dkr-restrict-container-host-resource-access
   ```
2. Start a container named `sec-bounded` from `alpine:3.18.5` with `--pids-limit=64`, `--memory=64m`, and `--cpus=0.5` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

