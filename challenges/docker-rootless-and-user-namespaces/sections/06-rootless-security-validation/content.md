# Rootless Security Validation

Before rolling out Rootless Docker or `userns-remap` to production hosts, operators validate three things:

1. **Daemon & socket posture:** `dockerd` runs as an unprivileged user (for Rootless) and the socket lives under `$XDG_RUNTIME_DIR/docker.sock` rather than `/var/run/docker.sock`.
2. **Namespace isolation:** Container processes run with mapped subordinate UIDs/GIDs (`uid_map` / `gid_map`) rather than `0 -> 0`.
3. **Compatibility readiness:** Cgroup v2 is active for resource limits, and workloads do not depend on privileged ports `< 1024` or `--network=host`.

---

## Lab Tasks

### Task 1: Validate Rootless Daemon Security (`dkr-validate-rootless-daemon-security`)

1. Start the lab:
   ```bash
   tld start dkr-validate-rootless-daemon-security
   ```
2. Audit the staged daemon posture files in `$HOME/rl-labs/val-daemon/daemon-posture.json` and record `rootless=true` and `socket_mode=0600` validation findings in `validation.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Audit User Namespace Isolation (`dkr-audit-user-namespace-isolation`)

1. Start the lab:
   ```bash
   tld start dkr-audit-user-namespace-isolation
   ```
2. Audit the running `rl-audit-ctr` container (`User` and `HostConfig.UsernsMode`) and write the audit summary to `$HOME/rl-labs/audit-userns/isolation-audit.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Build Rootless Deployment Checklist (`dkr-build-rootless-deployment-checklist`)

1. Start the lab:
   ```bash
   tld start dkr-build-rootless-deployment-checklist
   ```
2. Write an executable pre-flight script `$HOME/rl-labs/rl-checklist/check-rootless.sh` that verifies `newuidmap`, `/etc/subuid`, and `/sys/fs/cgroup/cgroup.controllers`, and run it to produce `checklist-result.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

