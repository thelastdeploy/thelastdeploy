# Storage Driver Comparison and Compatibility

Selecting a Docker storage driver depends on the Linux kernel, backing filesystem features (such as `d_type` support), and whether Docker runs natively, rootless, or inside a virtualized/nested environment.

## Common Docker Storage Drivers

| Driver | Backing Filesystem | Notes |
| :--- | :--- | :--- |
| **`overlay2`** | `ext4` / `xfs` (with `ftype=1`) | Historical default graph driver on modern Linux |
| **`overlayfs`** | containerd snapshotter | Modern containerd image-store driver |
| **`fuse-overlayfs`** | User-space FUSE | Used in rootless or nested environments lacking kernel unprivileged overlayfs |
| **`btrfs` / `zfs`** | `btrfs` / `zfs` | Native filesystem snapshots; requires matching backing pool |
| **`vfs`** | Any | Full copy per layer (no CoW); slow and disk-heavy, fallback/testing only |

`docker info` reports both the active `Storage Driver` and its `DriverStatus` (including `Backing Filesystem` and `Supports d_type`).

## Lab Tasks

- [Identify Active Docker Storage Driver](lab:dkr-identify-active-docker-storage-driver)
- [Compare overlay2 and Other Storage Drivers](lab:dkr-compare-overlay2-and-other-storage-drivers)
- [Inspect Storage Driver Filesystem Support](lab:dkr-inspect-storage-driver-filesystem-support)
- [Evaluate Storage Driver Compatibility](lab:dkr-evaluate-storage-driver-compatibility)

