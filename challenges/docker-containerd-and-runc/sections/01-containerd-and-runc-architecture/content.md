# containerd and runc Architecture

Docker delegates container execution to two dedicated lower-level components: **`containerd`** (an industry-standard container supervisor daemon) and **`runc`** (the reference OCI runtime CLI).

---

## Responsibility Boundaries

| Component | Type | Responsibilities |
| :--- | :--- | :--- |
| **`dockerd`** | Daemon | REST API, Docker Compose/Swarm, bridge networking, volumes, build orchestration |
| **`containerd`** | Daemon (`/run/containerd/containerd.sock`) | Image pull/push, content-addressed blob store, rootfs snapshotters, container/task lifecycle |
| **`containerd-shim-runc-v2`** | Per-container process | Keeps container stdio & exit status alive; decouples running containers from `containerd`/`dockerd` restarts |
| **`runc`** | Short-lived CLI | Consumes OCI `config.json` + `rootfs/`, calls `clone(2)`, sets up namespaces/cgroups, execs `PID 1`, and exits |

---

## About `ctr`

`ctr` is containerd's built-in debugging and administrative CLI. Unlike `docker`, `ctr` talks directly to `/run/containerd/containerd.sock` and is **not** intended as a stable replacement for `docker` (its flags can change across containerd releases), making it ideal for low-level inspection and troubleshooting.

