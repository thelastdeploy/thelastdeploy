# Runtime Integration and Troubleshooting

When a container fails to start, knowing how to inspect `dockerd`, `containerd` (`ctr -n moby`), `containerd-shim`, and `runc` lets you isolate **where** in the chain the error occurred:

- **`containerd` layer errors:** Missing/corrupt snapshot, missing content blob, or shim socket error.
- **`runc` layer errors:** Invalid OCI `config.json`, missing binary (`exec: ... no such file or directory`), or cgroup/namespace permission error.

---

## Lab Tasks

### Task 1: Trace Docker -> containerd -> runc Execution Path (`dkr-trace-docker-containerd-runc-execution-path`)

1. Start the lab:
   ```bash
   tld start dkr-trace-docker-containerd-runc-execution-path
   ```
2. Trace `cr-trace-ctr` across `docker inspect` (`.Id`, `.State.Pid`), `ctr -n moby tasks ls`, and `ps` (`containerd-shim`), recording the full chain in `$HOME/cr-labs/trace-path/chain.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Investigate containerd Runtime Errors (`dkr-investigate-containerd-runtime-errors`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-containerd-runtime-errors
   ```
2. Inspect `cr-ctrd-err` in both `docker inspect` and `ctr -n moby containers info` to diagnose why it failed (`State.ExitCode` / `State.Error`), recording the diagnosis in `$HOME/cr-labs/ctrd-err/diagnosis.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Diagnose runc Container Creation Failures (`dkr-diagnose-runc-container-creation-failures`)

1. Start the lab:
   ```bash
   tld start dkr-diagnose-runc-container-creation-failures
   ```
2. Fix the broken `runc` bundle at `$HOME/cr-labs/runc-fail` (invalid `root.path: "/nonexistent-rootfs"`) so `runc run cr-runc-fixed` outputs `runc-fixed-ok` to `fixed.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

