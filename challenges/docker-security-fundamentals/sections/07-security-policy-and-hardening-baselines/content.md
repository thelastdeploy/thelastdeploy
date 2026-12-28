# Security Policy and Hardening Baselines

A **container security baseline** turns individual Docker flags into a repeatable, enforceable standard that every workload must satisfy before entering production.

---

## Standard Container Hardening Baseline

A practical baseline for general-purpose stateless services includes:

```bash
docker run -d --name baseline-app \
  --user 10001:10001 \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid \
  --cap-drop=ALL \
  --security-opt no-new-privileges:true \
  --pids-limit=64 \
  --memory=64m \
  alpine:3.18.5 sleep infinity
```

| Baseline Control | Flag | Protection |
| :--- | :--- | :--- |
| Non-root user | `--user 10001:10001` | Prevents root UID inside container |
| Immutable rootfs | `--read-only` | Prevents binary/config tampering |
| Dropped capabilities | `--cap-drop=ALL` | Removes kernel capability privileges |
| No privilege escalation | `--security-opt no-new-privileges:true` | Blocks setuid/setgid escalation |
| Resource bounds | `--pids-limit=64 --memory=64m` | Mitigates fork bombs & OOM DoS |

---

## Lab Tasks

### Task 1: Apply Container Security Baseline (`dkr-apply-container-security-baseline`)

1. Start the lab:
   ```bash
   tld start dkr-apply-container-security-baseline
   ```
2. Launch `sec-baseline-app` from `alpine:3.18.5` applying all five baseline controls (`--user 10001:10001`, `--read-only`, `--cap-drop=ALL`, `--security-opt no-new-privileges:true`, `--pids-limit=64`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Validate Security Baseline Compliance (`dkr-validate-security-baseline-compliance`)

1. Start the lab:
   ```bash
   tld start dkr-validate-security-baseline-compliance
   ```
2. Check `sec-svc-a` and `sec-svc-b` against the baseline (`Non-root user`, `ReadonlyRootfs=true`, `CapDrop=ALL`, `no-new-privileges`) and record which container is `COMPLIANT` and which is `NON_COMPLIANT` in `$HOME/sec-labs/compliance/compliance-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Security Baseline Violations (`dkr-investigate-security-baseline-violations`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-security-baseline-violations
   ```
2. Remediate the non-compliant container `sec-violator` by recreating it with the full security baseline applied (`--user 10001:10001`, `--read-only`, `--cap-drop=ALL`, `--security-opt no-new-privileges:true`).
3. Validate your solution:
   ```bash
   tld check
   ```

