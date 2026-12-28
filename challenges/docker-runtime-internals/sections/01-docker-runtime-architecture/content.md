# Docker Runtime Architecture

When you execute `docker run alpine echo hello`, the `docker` CLI does **not** create Linux namespaces or start processes itself. Instead, a layered pipeline of daemons and shims translates that CLI command into kernel system calls.

---

## The Runtime Execution Stack

```text
[ docker CLI ]
      |  HTTP/JSON over /var/run/docker.sock
      v
[ dockerd (Docker Engine) ]   <-- Images, networks, volumes, auth, REST API
      |  gRPC over /run/containerd/containerd.sock
      v
[ containerd ]                <-- Container lifecycle, snapshotters, OCI bundle prep
      |  TTRPC
      v
[ containerd-shim-runc-v2 ]   <-- Per-container shim (stdio pipes, exit status, daemonless detach)
      |  Spawns & exits
      v
[ runc (OCI Runtime) ]        <-- Calls clone(2), sets up namespaces/cgroups, execs PID 1
      |
      v
[ Container PID 1 ]
```

---

## Why `containerd-shim` Exists

`runc` is a **short-lived CLI binary**: it creates the container, starts `PID 1`, and exits immediately. `containerd-shim-runc-v2` stays alive as the parent/reaper of the container's `PID 1` so that:

1. `dockerd` and `containerd` can be restarted or upgraded without killing running containers (`live-restore`).
2. Container `stdout`/`stderr` pipes and exit codes are preserved reliably even if the daemon is busy.

