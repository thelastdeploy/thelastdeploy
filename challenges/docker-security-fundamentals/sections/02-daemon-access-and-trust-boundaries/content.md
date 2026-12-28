# Daemon Access and Trust Boundaries

Because `dockerd` runs with `root` privileges on traditional Docker installations, **granting access to the Docker daemon is equivalent to granting passwordless `root` access on the host**.

---

## Auditing Daemon Access & Socket Permissions

1. **Inspect the Unix socket:**
   ```bash
   ls -la /var/run/docker.sock
   # Expected: srw-rw---- 1 root docker ... /var/run/docker.sock
   ```
   Any user in the `docker` group can read and write to this socket.
2. **Audit `docker` group members:**
   ```bash
   getent group docker
   ```
3. **Check for unauthenticated TCP listeners:**
   Verify `dockerd` is not listening on `0.0.0.0:2375` (unencrypted HTTP API without TLS client verification).

---

## Why Mounting `/var/run/docker.sock` Is Dangerous

Mounting `-v /var/run/docker.sock:/var/run/docker.sock` into an untrusted container allows that container to spawn sibling containers with `-v /:/host --privileged`, immediately gaining full host `root` control.

---

## Lab Tasks

### Task 1: Inspect Docker Daemon Access (`dkr-inspect-docker-daemon-access`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-docker-daemon-access
   ```
2. Inspect the running `dockerd` process flags and `docker info` security options, saving the findings to `$HOME/sec-labs/daemon-access/daemon-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Audit Docker Socket Permissions (`dkr-audit-docker-socket-permissions`)

1. Start the lab:
   ```bash
   tld start dkr-audit-docker-socket-permissions
   ```
2. Inspect `/var/run/docker.sock` ownership and octal permissions using `stat` and record them in `$HOME/sec-labs/socket-perms/socket-audit.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Audit Docker Group Membership (`dkr-audit-docker-group-membership`)

1. Start the lab:
   ```bash
   tld start dkr-audit-docker-group-membership
   ```
2. Audit `/etc/group` (`getent group docker`) and record the `docker` group GID and member list in `$HOME/sec-labs/group-audit/docker-group.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Evaluate Docker Daemon Exposure Risks (`dkr-evaluate-docker-daemon-exposure-risks`)

1. Start the lab:
   ```bash
   tld start dkr-evaluate-docker-daemon-exposure-risks
   ```
2. Inspect the running containers (`sec-risky-sock` and `sec-safe-app`) to identify which container mounts `/var/run/docker.sock`, and record its name in `$HOME/sec-labs/exposure/exposed-container.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

