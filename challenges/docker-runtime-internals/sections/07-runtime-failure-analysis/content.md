# Runtime Failure Analysis

When a container fails, distinguishing **Engine-level errors** (missing image, port conflict, invalid mount source) from **OCI runtime-level errors** (`exec format error`, `permission denied`, `OOMKilled`, missing binary) dramatically speeds up incident triage.

---

## Engine vs. Runtime Boundary Triage

| Symptom | Boundary | Typical Root Cause |
| :--- | :--- | :--- |
| `docker create` fails | Engine (`dockerd`) | Missing image, invalid flag, bad network |
| `State.Status=created`, `ExitCode=127` / `126` | OCI Runtime (`runc`) | Missing binary (`127`) or non-executable (`126`) |
| `State.OOMKilled=true`, `ExitCode=137` | Linux Kernel cgroup | Container exceeded `--memory` limit |
| `State.Status=exited`, `ExitCode=0` immediately | Application (`PID 1`) | Process backgrounded or finished immediately |

---

## Lab Tasks

### Task 1: Investigate Container Runtime Errors (`dkr-investigate-container-runtime-errors`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-container-runtime-errors
   ```
2. Inspect `rti-err-127`, `rti-err-126`, and `rti-err-oom` to classify each container's `ExitCode` and `State.Error` / `OOMKilled` in `$HOME/rti-labs/rt-errors/classification.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Diagnose Container Runtime State Mismatch (`dkr-diagnose-container-runtime-state-mismatch`)

1. Start the lab:
   ```bash
   tld start dkr-diagnose-container-runtime-state-mismatch
   ```
2. Inspect `rti-mismatch` (a container stuck in `created` state because it was never started, or exited immediately) and start/recreate it so it runs cleanly with `State.Status=running` and `State.Pid > 0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Build Container Runtime Diagnostic Report (`dkr-build-container-runtime-diagnostic-report`)

1. Start the lab:
   ```bash
   tld start dkr-build-container-runtime-diagnostic-report
   ```
2. Create an executable script `$HOME/rti-labs/diag-report/rt-diag.sh` that takes a container name `$1` and outputs JSON with `name`, `status`, `pid`, `exit_code`, and `oom_killed`, and run it on `rti-diag-target`.
3. Validate your solution:
   ```bash
   tld check
   ```

