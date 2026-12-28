## How Docker Creates Containers

When a container starts, Docker coordinates storage, networking, process supervision, and Linux kernel isolation. Tracing a live container back to its host PID and shim process makes this pipeline concrete.

---

## 1. Step-by-Step Container Creation

When you run `docker run -d --name web alpine:3.18.5 sleep 1000`, the following steps occur:

1. **CLI -> `dockerd`**: The `docker` CLI sends `POST /containers/create` (and then `POST /containers/{id}/start`) to `/var/run/docker.sock`.
2. **Image & Writable Layer**: `dockerd` ensures the image is present locally and prepares a thin writable layer on top of the read-only image layers using the configured storage driver (such as `overlay2`).
3. **`dockerd` -> `containerd`**: `dockerd` instructs `containerd` over gRPC to create and start the container task.
4. **`containerd` -> `containerd-shim-runc-v2`**: `containerd` spawns a dedicated shim process for the container.
5. **Shim -> `runc` -> Kernel**: The shim invokes `runc`, which creates Linux namespaces (`pid`, `net`, `mnt`, `ipc`, `uts`), applies cgroups, and executes `sleep 1000` inside the new namespaces. `runc` then exits, leaving `containerd-shim-runc-v2` as the container's parent process on the host.

---

## 2. Inspecting the Live Process Tree

Every running container process is a real Linux process visible on the host:

```bash
# Get the host PID of the container's main process
CONTAINER_PID=$(docker inspect <container> --format '{{.State.Pid}}')

# Inspect its parent process (PPID) — the containerd-shim-runc-v2 process
SHIM_PID=$(ps -o ppid= -p "$CONTAINER_PID" | xargs)
ps -p "$SHIM_PID","$CONTAINER_PID" -o pid,ppid,comm
```

---

## 3. Container Runtime Metadata

`docker inspect` exposes the runtime configuration that `dockerd` and `containerd` wired up for the container:

- **OCI Runtime**: `{{.HostConfig.Runtime}}` (usually `runc`)
- **Network Mode**: `{{.HostConfig.NetworkMode}}` (usually `default` or `bridge`)
- **Storage / Graph Driver**: `{{.GraphDriver.Name}}` (for example, `overlay2` or `vfs`)
- **Container PID & Status**: `{{.State.Pid}}` and `{{.State.Status}}`

---

## Lab Tasks

### Task 1: Trace container creation (`dkr-trace-container-creation`)

1. Start the lab:

   ```bash
   tld start dkr-trace-container-creation
   ```

2. A container named `arch-trace-box` is running. Find its host PID.
3. Find the parent process ID (`PPID`) of that PID (its `containerd-shim-runc-v2` process).
4. Save both PIDs to `$HOME/docker-arch/trace_pids.txt`:
   ```text
   container_pid=<container-pid>
   shim_pid=<shim-pid>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate container runtime metadata (`dkr-investigate-container-runtime-metadata`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-container-runtime-metadata
   ```

2. A container named `arch-meta-target` is running. Use `docker inspect` to retrieve:
   - `{{.HostConfig.Runtime}}`
   - `{{.HostConfig.NetworkMode}}`
   - `{{.GraphDriver.Name}}`
3. Write them to `$HOME/docker-arch/runtime_meta.txt`:
   ```text
   runtime=<runtime>
   network_mode=<network-mode>
   graph_driver=<graph-driver>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Map Docker container components (`dkr-map-docker-container-components`)

1. Start the lab:

   ```bash
   tld start dkr-map-docker-container-components
   ```

2. A container named `arch-map-target` is running. Map the running process chain for this container by finding:
   - `dockerd_pid`: PID of `dockerd`
   - `containerd_pid`: PID of `containerd`
   - `shim_pid`: PPID of `arch-map-target`'s container PID
   - `container_pid`: Host PID of `arch-map-target`
3. Save all four values to `$HOME/docker-arch/component_map.txt`:
   ```text
   dockerd_pid=<pid>
   containerd_pid=<pid>
   shim_pid=<pid>
   container_pid=<pid>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

