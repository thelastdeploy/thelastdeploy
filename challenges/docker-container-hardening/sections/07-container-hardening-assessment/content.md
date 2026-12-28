# Container Hardening Assessment

Hardening a real workload means evaluating **all** runtime dimensions together: non-root `USER`, `--read-only` rootfs with scoped `tmpfs`, `--cap-drop=ALL`, `no-new-privileges:true`, `--pids-limit`, and isolated networking.

---

## Hardening Assessment Checklist

| Check | Expected Value |
| :--- | :--- |
| `Config.User` | Non-root (e.g., `10001:10001`) |
| `HostConfig.Privileged` | `false` |
| `HostConfig.ReadonlyRootfs` | `true` |
| `HostConfig.CapDrop` | `["ALL"]` |
| `HostConfig.SecurityOpt` | Contains `no-new-privileges:true` |
| `HostConfig.PidMode` | Not `host` |

---

## Lab Tasks

### Task 1: Audit Container Runtime Security Settings (`dkr-audit-container-runtime-security-settings`)

1. Start the lab:
   ```bash
   tld start dkr-audit-container-runtime-security-settings
   ```
2. Audit `hrd-audit-app` using `docker inspect` and save its runtime security JSON summary to `$HOME/hrd-labs/audit/runtime-audit.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Harden Existing Container Deployment (`dkr-harden-existing-container-deployment`)

1. Start the lab:
   ```bash
   tld start dkr-harden-existing-container-deployment
   ```
2. Harden the insecure `app` service in `$HOME/hrd-labs/harden-compose/compose.yaml` (`user: "10001:10001"`, `read_only: true`, `tmpfs: ["/tmp:rw,noexec,nosuid"]`, `cap_drop: ["ALL"]`, `security_opt: ["no-new-privileges:true"]`, `pids_limit: 64`) and redeploy it.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Validate Container Hardening Policy (`dkr-validate-container-hardening-policy`)

1. Start the lab:
   ```bash
   tld start dkr-validate-container-hardening-policy
   ```
2. Write an executable policy validator script `$HOME/hrd-labs/pol-val/validate-hardening.sh` that checks a container `$1` for `Privileged==false`, `ReadonlyRootfs==true`, non-empty `Config.User`, and `CapDrop` containing `ALL`, and verify it passes `hrd-pol-pass` and rejects `hrd-pol-fail`.
3. Validate your solution:
   ```bash
   tld check
   ```

