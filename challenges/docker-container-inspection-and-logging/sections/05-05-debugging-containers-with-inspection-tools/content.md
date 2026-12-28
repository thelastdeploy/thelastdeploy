## Debugging Containers with Inspection Tools

Combining `docker inspect`, `docker top`, and `docker logs` gives you a complete picture when diagnosing why a container exited, failed to start, or is behaving unexpectedly.

---

## 1. Investigating Exit States (`ExitCode` and `OOMKilled`)

When a container stops, `docker inspect` reveals why:

```bash
docker inspect my-app --format 'status={{.State.Status}} exit={{.State.ExitCode}} oom={{.State.OOMKilled}}'
```

- `ExitCode: 0`: Clean exit.
- `ExitCode: 137` + `OOMKilled: true`: Killed by the kernel Out-Of-Memory killer.
- `ExitCode: 127`: Command or binary not found.
- Other non-zero exit codes: Application-specific error.

---

## 2. Identifying Startup Failures (`State.Error`)

If the container's entrypoint binary is missing or unexecutable, the container never starts and `State.Error` records the OCI runtime error message:

```bash
docker inspect broken-app --format 'status={{.State.Status}} exit={{.State.ExitCode}} error={{.State.Error}}'
```

---

## 3. Correlating State, Processes, and Logs

A container showing `running` in `docker ps` might still be misbehaving. Correlating:
1. `docker inspect` (state & config),
2. `docker top` (actual running processes), and
3. `docker logs` (application output)

confirms both that the container is alive and that the expected service process is healthy.

---

## Lab Tasks

### Task 1: Investigate container exit state (`dkr-investigate-container-exit-state`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-container-exit-state
   ```

2. Container `insp-exit-app` has stopped. Inspect its `State.Status`, `State.ExitCode`, and `State.OOMKilled`.
3. Write them to `$HOME/insp-labs/exit_state.txt`:
   ```text
   status=<status>
   exit_code=<exit-code>
   oom_killed=<true|false>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Identify container startup failures (`dkr-identify-container-startup-failures`)

1. Start the lab:

   ```bash
   tld start dkr-identify-container-startup-failures
   ```

2. Container `insp-fail-start` failed during startup. Inspect its `State.Status`, `State.ExitCode`, and `State.Error`.
3. Record `failed=yes` and `exit_code=<exit-code>` in `$HOME/insp-labs/startup_fail.txt`:
   ```text
   failed=yes
   exit_code=<exit-code>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Correlate container state, processes, and logs (`dkr-correlate-container-state-processes-and-logs`)

1. Start the lab:

   ```bash
   tld start dkr-correlate-container-state-processes-and-logs
   ```

2. Container `insp-corr-app` is running. Correlate its container state, active process name, and readiness log line.
3. Write the correlated findings to `$HOME/insp-labs/correlation.txt`:
   ```text
   status=<status>
   process=<process-name>
   log=<readiness-log-line>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

