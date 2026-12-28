# containerd Tasks and Shim Management

In `containerd`, a **container** and a **task** are two distinct objects:

- **Container (`ctr -n moby containers ls`):** Persistent metadata (ID, image, OCI `Spec`, snapshot key). Exists even when stopped.
- **Task (`ctr -n moby tasks ls`):** The live running OS process (`PID`, `STATUS = RUNNING / PAUSED / STOPPED`). Exists only while a container is active.

Each running task is supervised by a dedicated **`containerd-shim-runc-v2`** process on the host, launched with `-id <container_id> -namespace moby`.

---

## Lab Tasks

### Task 1: Inspect containerd Container Objects (`dkr-inspect-containerd-container-objects`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-containerd-container-objects
   ```
2. Inspect `cr-obj-ctr`'s containerd object metadata (`ctr -n moby containers info <cid>`) and save it to `$HOME/cr-labs/ctrd-obj/container-info.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect containerd Running Tasks (`dkr-inspect-containerd-running-tasks`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-containerd-running-tasks
   ```
2. List live tasks in `moby` (`ctr -n moby tasks ls`) and verify `cr-task-ctr`'s task ID and PID appear in `$HOME/cr-labs/ctrd-tasks/tasks.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Examine containerd Shim Processes (`dkr-examine-containerd-shim-processes`)

1. Start the lab:
   ```bash
   tld start dkr-examine-containerd-shim-processes
   ```
2. Find the `containerd-shim-runc-v2` process supervising `cr-shim-ctr` via `ps -ef` and save that process line to `$HOME/cr-labs/shims/shim-proc.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Correlate containerd Tasks with Shims (`dkr-correlate-containerd-tasks-with-shims`)

1. Start the lab:
   ```bash
   tld start dkr-correlate-containerd-tasks-with-shims
   ```
2. Correlate `cr-corr-ctr`'s task PID (`ctr -n moby tasks ls`) with its parent `containerd-shim-runc-v2` PID (`ps -o ppid=`) and record `task_pid=<pid>` and `shim_pid=<ppid>` in `$HOME/cr-labs/corr-shim/correlation.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

