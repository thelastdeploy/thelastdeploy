# Container Process and Execution Model

Inside a container's PID namespace, the command launched by `ENTRYPOINT` + `CMD` runs as **PID 1**. On the host, that exact same process has a normal host PID whose parent (`PPID`) is `containerd-shim-runc-v2`.

---

## PID 1 and Signal Handling

In Linux, **PID 1 receives special kernel signal rules**:

- Signals without an explicit handler (such as `SIGTERM`) are **ignored by PID 1** unless the process installs a signal handler or uses an init wrapper (`--init` / `tini`).
- If a container runs `sh -c "sleep infinity"` (shell form), `sh` is PID 1 and `sleep` is a child—`docker stop` sends `SIGTERM` to `sh`, which may not forward it, causing Docker to wait for the grace period and send `SIGKILL` (`ExitCode: 137`).
- Using `exec` (`sh -c "exec sleep infinity"`) or exec-form `["sleep", "infinity"]` replaces the shell so the target process becomes PID 1 directly.

---

## Lab Tasks

### Task 1: Inspect Container Init Process (`dkr-inspect-container-init-process`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-init-process
   ```
2. Inspect `rti-pid1` both inside (`docker exec rti-pid1 ps -o pid,comm`) and from the host (`State.Pid` + `/proc/<host_pid>/cmdline`), saving the host PID to `$HOME/rti-labs/pid1/host-pid.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Investigate Container Process Hierarchy (`dkr-investigate-container-process-hierarchy`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-container-process-hierarchy
   ```
2. Trace the host `PPID` of `rti-hier`'s `State.Pid` via `ps -o pid,ppid,comm -p <host_pid>` to confirm its parent is `containerd-shim-runc-v2`, saving the `ps` output to `$HOME/rti-labs/hier/shim-parent.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Examine Container Process Signals (`dkr-examine-container-process-signals`)

1. Start the lab:
   ```bash
   tld start dkr-examine-container-process-signals
   ```
2. Start `rti-sig-trap` with a `trap 'echo CAUGHT_TERM; exit 0' TERM` handler, stop it with `docker stop rti-sig-trap`, and verify `CAUGHT_TERM` appears in `docker logs` and `ExitCode` is `0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Analyze Container Exit and Restart Behavior (`dkr-analyze-container-exit-and-restart-behavior`)

1. Start the lab:
   ```bash
   tld start dkr-analyze-container-exit-and-restart-behavior
   ```
2. Inspect `rti-restart-onfail` (`--restart=on-failure:2`) and record its `RestartCount` and `State.ExitCode` into `$HOME/rti-labs/exit-restart/restart-info.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

