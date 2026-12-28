# Container Storage Architecture

A container image is not a single monolithic disk image — it is a stack of **immutable, content-addressed filesystem layers**. When you start a container, Docker mounts those read-only image layers together and places a thin **writable container layer** on top.

## Graph Drivers vs. Containerd Snapshotters

Docker Engine supports two storage architectures depending on daemon configuration:

| Architecture | Examples | How It Works |
| :--- | :--- | :--- |
| **Legacy Graph Drivers** | `overlay2`, `fuse-overlayfs`, `vfs` | Managed directly by `dockerd` under `/var/lib/docker/<driver>/` |
| **Containerd Snapshotters** | `overlayfs`, `stargz`, `native` | Managed by `containerd` as content-addressed snapshots; `docker info` reports `driver-type: io.containerd.snapshotter.v1` |

**Important distinctions:**
- `overlay2` is the historical Docker graph driver name; modern Docker Engine configurations using containerd image store report `overlayfs` instead.
- Native Linux, Docker Desktop, and WSL2 expose different backing filesystems and mount layouts. Always inspect `docker info` and `docker inspect` dynamically rather than assuming `/var/lib/docker` layout.
- Never modify files directly inside Docker's internal storage directories (`/var/lib/docker` or `/var/lib/containerd`); always treat them as read-only for diagnostics.

