## Docker Engine Overview

When you run `docker run nginx`, it feels like a single program is doing everything. In reality, **Docker Engine** is a modular stack of specialized components working together—from the CLI command you type down to the Linux kernel features that isolate the process.

Understanding this architecture makes it much easier to debug startup failures, interpret `docker info` output, and understand how containers actually run on a Linux host.

---

## 1. The Four Core Layers of Docker Engine

Docker Engine is composed of four distinct layers:

1. **Docker CLI (`docker`)**: The command-line client you interact with. It parses your command, builds a REST API request, and sends it to the Docker daemon. It does **not** run containers itself.
2. **Docker Daemon (`dockerd`)**: The persistent background server. It exposes the Docker Engine REST API, manages images, networks, volumes, and build pipelines, and delegates container lifecycle execution to `containerd`.
3. **`containerd` & Shims (`containerd-shim-runc-v2`)**: An industry-standard container supervisor daemon. `containerd` manages image pulls, snapshots, and container execution lifecycles. Each running container gets a lightweight **shim** process so containers can keep running even if `dockerd` restarts.
4. **OCI Runtime (`runc`)**: A lightweight, low-level CLI tool that talks directly to the Linux kernel to create namespaces (`pid`, `net`, `mnt`, `ipc`, `uts`), configure cgroups (CPU/memory limits), and launch the container's entrypoint process—then exits, leaving the shim as the container's parent.

```text
+-------------------------------------------------------------------+
|  User / Automation                                                |
|  $ docker run -d nginx                                            |
+---------------------------------+---------------------------------+
                                  |  REST API over /var/run/docker.sock
                                  v
+-------------------------------------------------------------------+
|  dockerd (Docker Daemon)                                          |
|  - Engine REST API, auth, networks, volumes, image orchestration  |
+---------------------------------+---------------------------------+
                                  |  gRPC over /run/containerd/containerd.sock
                                  v
+-------------------------------------------------------------------+
|  containerd                                                       |
|  - Content store, snapshots, container lifecycle supervision      |
+---------------------------------+---------------------------------+
                                  |  Spawns per-container shim
                                  v
+-------------------------------------------------------------------+
|  containerd-shim-runc-v2  --->  runc (creates & exits)            |
+---------------------------------+---------------------------------+
                                  |  syscalls (clone, unshare, cgroups)
                                  v
+-------------------------------------------------------------------+
|  Linux Kernel (Namespaces, Cgroups, OverlayFS)                    |
+-------------------------------------------------------------------+
```

---

## 2. Why Is Docker Split Into Multiple Components?

Splitting the engine into separate daemons and runtimes solves real operational problems:

- **Daemonless container survival**: Because `containerd-shim-runc-v2` sits between `containerd` and the container process, upgrading or restarting `dockerd` does not have to kill running containers (when live-restore is enabled).
- **OCI standardization**: `runc` implements the Open Container Initiative (OCI) runtime specification. Because `dockerd` and `containerd` rely on OCI standards, you can even swap `runc` for alternative runtimes (such as `crun`, `kata-containers`, or `gVisor`) without changing how you use the `docker` CLI.
- **Remote and programmatic control**: Because `docker` talks to `dockerd` over a REST API, any tool—not just the `docker` CLI—can manage containers using HTTP requests over the Unix socket or a secured TCP endpoint.

---

## 3. What You Will Practice in This Module

In the sections ahead, you will inspect each of these layers directly on a live Docker host:

- Inspecting the **CLI vs. Daemon** split and engine metadata.
- Examining **`dockerd`**, **`containerd`**, **`systemd`**, and `/etc/docker/daemon.json`.
- Querying the **Docker Engine REST API** directly over `/var/run/docker.sock`.
- Tracing **how containers are created** down to shim processes and runtime metadata.
- Following **pull, start, and stop workflows** across the engine stack.

