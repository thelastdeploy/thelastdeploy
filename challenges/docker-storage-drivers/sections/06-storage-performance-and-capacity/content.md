# Storage Performance and Capacity

Every write to a container's **writable layer** passes through the storage driver (or snapshotter) and incurs copy-on-write overhead on first modification of lower-layer files. By contrast, **volumes** and **bind mounts** bypass the union filesystem completely and write directly to the host filesystem.

## Capacity Accounting

Use `docker system df` and `docker system df -v` to inspect:
- **Images**: Shared read-only layer footprint (`SHARED SIZE` vs. `UNIQUE SIZE`).
- **Containers**: Writable layer consumption (`SIZE` column).
- **Local Volumes** and **Build Cache**: Independent storage pools.

## Performance Best Practices

- Keep container writable layers small and ephemeral.
- Route write-heavy workloads (databases, logs, caches) to **Docker volumes** or **tmpfs** mounts rather than the OverlayFS upper layer.
- Be aware that modifying large existing image files triggers full-file copy-up into the upper layer.

## Lab Tasks

- [Measure Container Layer Write Performance](lab:dkr-measure-container-layer-write-performance)
- [Analyze Container Storage Consumption](lab:dkr-analyze-container-storage-consumption)
- [Investigate Writable Layer Performance Impact](lab:dkr-investigate-writable-layer-performance-impact)

