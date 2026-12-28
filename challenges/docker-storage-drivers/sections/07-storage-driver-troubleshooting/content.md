# Storage Driver Troubleshooting

Storage driver issues typically surface in one of two places: **daemon startup** (when `dockerd` fails to initialize its graph driver or snapshotter) or **container runtime** (when mounting a container's merged rootfs or writing to its upper layer fails).

## Common Failure Patterns

| Symptom | Typical Root Cause | Diagnostic Signal |
| :--- | :--- | :--- |
| `dockerd` fails on startup with `d_type` error | XFS formatted with `ftype=0` | `xfs_info` / `dockerd` log: `backing xfs filesystem is formatted without d_type support` |
| `dockerd` rejects `storage-driver` | Conflicting `storage-driver` vs. `containerd-snapshotter` | `/etc/docker/daemon.json` and `journalctl -u docker` |
| `overlayfs: failed to mount` / `EXDEV` | `upperdir` and `workdir` on different filesystems or nested overlay-on-overlay | `mount` / `stat -fc %T` |
| `no space left on device` on container write | Backing filesystem full or inode exhaustion (`df -i`) | `df -h`, `df -i`, `docker system df` |

> [!IMPORTANT]
> Never manually delete or edit subdirectories under `/var/lib/docker` or `/var/lib/containerd` to "fix" a broken container — use `docker rm`, `docker image rm`, or `docker system prune` so metadata and on-disk layers stay consistent.

## Lab Tasks

- [Diagnose Storage Driver Initialization Failures](lab:dkr-diagnose-storage-driver-initialization-failures)
- [Investigate Container Layer Mount Failures](lab:dkr-investigate-container-layer-mount-failures)
- [Build Docker Storage Diagnostic Report](lab:dkr-build-docker-storage-diagnostic-report)

