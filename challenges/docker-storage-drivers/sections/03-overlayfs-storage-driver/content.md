# OverlayFS Storage Driver

**OverlayFS** is a modern union filesystem built into the Linux kernel. Docker uses it both in the legacy `overlay2` graph driver and in the `overlayfs` containerd snapshotter.

## OverlayFS Directory Roles

An OverlayFS mount combines four directory roles:

| Directory | Role | Mutability |
| :--- | :--- | :--- |
| **`lowerdir`** | Read-only image layers (colon-separated stack) | Immutable |
| **`upperdir`** | Writable container layer where changes land | Read-write |
| **`merged`** | Unified filesystem view presented to the container | Merged view |
| **`workdir`** | Kernel scratch directory for atomic operations (e.g., copy-up) | Internal |

## Copy-Up and Whiteout Semantics

- **Copy-up**: When a process opens an existing `lowerdir` file for writing, OverlayFS copies the entire file into `upperdir` first, which can change its backing inode number and consumes space in the writable layer.
- **Whiteout**: When a container deletes a `lowerdir` file, OverlayFS creates a `0/0` character device (or whiteout marker) in `upperdir` so the file is hidden from `merged` without altering `lowerdir`.

> [!NOTE]
> Always inspect `GraphDriver.Data` with `docker inspect` or `docker diff` rather than modifying files inside `/var/lib/docker` or `/var/lib/containerd`.

## Lab Tasks

- [Inspect OverlayFS Storage Driver](lab:dkr-inspect-overlayfs-storage-driver)
- [Examine OverlayFS Layer Directories](lab:dkr-examine-overlayfs-layer-directories)
- [Investigate OverlayFS Copy-Up Operation](lab:dkr-investigate-overlayfs-copy-up-operation)
- [Analyze OverlayFS Whiteout Behavior](lab:dkr-analyze-overlayfs-whiteout-behavior)

