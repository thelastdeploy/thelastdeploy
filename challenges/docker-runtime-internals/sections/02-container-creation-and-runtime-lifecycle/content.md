# Container Creation and Runtime Lifecycle

`docker run` combines two distinct Engine operations: **`docker create`** (allocating writable snapshot + metadata without starting a process) and **`docker start`** (spawning the shim and `runc` to launch `PID 1`).

---

## Runtime State Machine

```text
docker create --> [ created ] --(docker start)--> [ running ] --(docker pause)--> [ paused ]
                                                      |                                |
                                             (exit / docker stop)              (docker unpause)
                                                      v                                |
                                                 [ exited ] <--------------------------+
```

- **`created`:** Rootfs snapshot and `HostConfig` exist, `.State.Pid` is `0`, no container process has been spawned.
- **`running`:** Shim is active, `.State.Pid` holds the host PID of container `PID 1`.
- **`paused`:** Kernel cgroup freezer suspends all container processes without terminating them.
- **`exited`:** `PID 1` terminated; `.State.ExitCode` and `.State.Error` record why.

---

## Lab Tasks

### Task 1: Trace Container Creation Lifecycle (`dkr-trace-container-creation-lifecycle`)

1. Start the lab:
   ```bash
   tld start dkr-trace-container-creation-lifecycle
   ```
2. Create `rti-lifecycle` with `docker create` (recording `State.Status` and `State.Pid`), start it with `docker start`, and record both pre-start and post-start states in `$HOME/rti-labs/lifecycle/states.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect Container Runtime State Transitions (`dkr-inspect-container-runtime-state-transitions`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-runtime-state-transitions
   ```
2. Transition `rti-transitions` through `pause` -> `unpause` -> `stop`, capturing `State.Status` at each phase into `$HOME/rti-labs/transitions/transitions.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Container Startup Failures (`dkr-investigate-container-startup-failures`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-container-startup-failures
   ```
2. Inspect `rti-fail-exec` (which failed during `runc` container startup) using `docker inspect` to extract `State.ExitCode` and `State.Error` into `$HOME/rti-labs/startup-fail/error.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

