## Docker Engine Component Interactions

Every Docker operation—pulling an image, starting a container, or stopping a workload—triggers a coordinated sequence of actions across the CLI, `dockerd`, `containerd`, the shim, and `runc`. Observing these transitions in real time with `docker events` and `docker inspect` ties the entire architecture together.

---

## 1. Image Pull Workflow (`docker pull`)

When you run `docker pull busybox:1.36`:

1. **CLI -> `dockerd`**: Sends `POST /images/create?fromImage=busybox&tag=1.36`.
2. **`dockerd` -> Registry**: Resolves the image manifest and layer digests from Docker Hub (or the configured registry).
3. **`containerd` Content Store**: Downloads each compressed layer blob, verifies its SHA-256 digest, and unpacks it into the snapshotter (`overlay2` / `vfs`).
4. **Local Registration**: `dockerd` records the image ID and tags so `docker image inspect` can read its `Id` and `RootFS.Layers`.

---

## 2. Container Start Workflow (`docker create` -> `docker start`)

Running a container is actually two distinct API operations:

1. **`docker create`**: `dockerd` allocates the container ID, writable layer, and metadata, leaving the container in the `created` state (`Pid: 0`, no shim or kernel namespaces yet).
2. **`docker start`**: `dockerd` tells `containerd` to start the task, which spawns `containerd-shim-runc-v2` and runs `runc` to create namespaces and start the process. The container transitions to `running` with a live host `Pid > 0`.

---

## 3. Container Stop Workflow (`docker stop`)

When you run `docker stop -t 2 <container>`:

1. **`dockerd` -> `containerd` -> Shim**: Sends `SIGTERM` to the container's PID 1 process.
2. **Grace Period**: Waits up to the `-t` timeout (default 10 seconds) for the process to exit cleanly.
3. **Forceful Termination**: If the process ignores `SIGTERM` (common with `sleep` or shell scripts without signal traps), `dockerd` sends `SIGKILL`, terminating the process immediately with exit code `137` (`128 + 9`).
4. **Cleanup of Runtime State**: `runc` / shim tears down the namespaces and reports `Status: exited` while preserving the container's writable layer and logs until `docker rm`.

You can watch all of these lifecycle transitions in real time with:

```bash
docker events
```

---

## Lab Tasks

### Task 1: Investigate image pull workflow (`dkr-investigate-image-pull-workflow`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-image-pull-workflow
   ```

2. Pull the `busybox:1.36` image.
3. Inspect `busybox:1.36` to retrieve its image `Id` and number of `RootFS.Layers`.
4. Save both to `$HOME/docker-arch/pull_workflow.txt`:
   ```text
   image_id=<image-id>
   layer_count=<count>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Trace container start workflow (`dkr-trace-container-start-workflow`)

1. Start the lab:

   ```bash
   tld start dkr-trace-container-start-workflow
   ```

2. Create a container named `arch-start-flow` from `alpine:3.18.5` running `sleep 1000` without starting it yet, and observe that its `State.Status` is `created` and `State.Pid` is `0`.
3. Now start `arch-start-flow` and inspect its new `State.Status` and `State.Pid`.
4. Save them to `$HOME/docker-arch/start_workflow.txt`:
   ```text
   status=<status>
   pid=<pid>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate container stop workflow (`dkr-investigate-container-stop-workflow`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-container-stop-workflow
   ```

2. A container named `arch-stop-flow` is running. Stop it with a 2-second grace period.
3. Inspect `arch-stop-flow` to check its `State.Status` and `State.ExitCode`.
4. Save both to `$HOME/docker-arch/stop_workflow.txt`:
   ```text
   status=<status>
   exit_code=<exit-code>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

