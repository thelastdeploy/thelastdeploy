# Containerd Snapshotter Architecture

Traditional Docker Engine managed image layers with its own **graph drivers** (`overlay2`, `aufs`, `devicemapper`), while **containerd** used **snapshotters** (`overlayfs`, `native`, `stargz`) for container root filesystems. Modern Docker Engine can opt into the **containerd image store**, unifying image storage and snapshot management under containerd.

## Graph Drivers vs. Snapshotters

- **Graph Driver (`overlay2`)**: Docker's built-in layer manager stores unpacked layers and mounts them for containers. Multi-platform image indexes and OCI artifacts have limited support.
- **Containerd Snapshotter (`overlayfs`)**: Snapshotters manage parent-child relationships between immutable **committed** snapshots (image layers) and **active** snapshots (container writable layers) directly in containerd's metadata store, enabling native OCI image indexes, lazy pulling (e.g., Stargz), and Wasm/artifact support.

When the containerd image store is enabled, `docker info` reports:
```text
Storage Driver: overlayfs
 driver-type: io.containerd.snapshotter.v1
```

## Lab Tasks

- [Explore Containerd Snapshotter Concepts](lab:dkr-explore-containerd-snapshotter-concepts)
- [Inspect Containerd Snapshotter Configuration](lab:dkr-inspect-containerd-snapshotter-configuration)
- [Compare OverlayFS and Containerd Snapshots](lab:dkr-compare-overlayfs-and-containerd-snapshots)

