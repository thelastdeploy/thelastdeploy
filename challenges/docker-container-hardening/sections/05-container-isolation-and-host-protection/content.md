# Container Isolation and Host Protection

Even a non-root container with dropped capabilities can compromise the host if it is given direct access to **host namespaces**, **sensitive host directories**, or **raw host devices**.

---

## Host Boundary Anti-Patterns

| Risky Flag | Impact | Hardened Alternative |
| :--- | :--- | :--- |
| `--pid=host` / `--ipc=host` | Container can inspect/signal host processes or shared memory | Default isolated PID & IPC namespaces |
| `-v /etc:/host-etc` or `-v /:/host` | Container can read host `/etc/shadow` or modify host configs | Mount only narrow, read-only (`:ro`) app data directories |
| `-v /var/run/docker.sock:...` | Root-equivalent control of `dockerd` | Never mount Docker socket into untrusted workloads |
| `--device /dev/...` | Direct hardware/kernel device access | Omit `--device` unless hardware access is strictly required |

---

## Lab Tasks

### Task 1: Restrict Container Host Namespace Access (`dkr-restrict-container-host-namespace-access`)

1. Start the lab:
   ```bash
   tld start dkr-restrict-container-host-namespace-access
   ```
2. Replace `hrd-host-ns` (currently running with `--pid=host --ipc=host`) with an isolated container of the same name using default private namespaces.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Protect Sensitive Host Paths (`dkr-protect-sensitive-host-paths`)

1. Start the lab:
   ```bash
   tld start dkr-protect-sensitive-host-paths
   ```
2. Audit `hrd-path-risk` (which mounts `/etc` read-write) and replace it with a container mounting only `$HOME/hrd-labs/paths/app-config:/etc/app:ro` read-only.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Restrict Container Device Access (`dkr-harden-restrict-device-access`)

1. Start the lab:
   ```bash
   tld start dkr-harden-restrict-device-access
   ```
2. Replace `hrd-dev-risk` (currently running with `--device /dev/zero:/dev/hzero`) with a clean container of the same name without any `--device` flags.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Review Container Security Boundaries (`dkr-review-container-security-boundaries`)

1. Start the lab:
   ```bash
   tld start dkr-review-container-security-boundaries
   ```
2. Inspect `hrd-bnd-a` and `hrd-bnd-b` for `PidMode`, `NetworkMode`, and `Mounts`, and record the container violating host isolation in `$HOME/hrd-labs/boundaries/violation.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

