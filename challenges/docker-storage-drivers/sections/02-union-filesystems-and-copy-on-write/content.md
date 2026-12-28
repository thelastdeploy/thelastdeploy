# Union Filesystems and Copy-on-Write

Union filesystems present multiple separate directory trees as a single merged filesystem view. In Docker, every container shares the read-only image layers below it while keeping its own isolated writable layer on top.

## How Copy-on-Write (CoW) Works

- **Reads** hit the topmost layer where the file exists (writable layer first, then down through image layers).
- **New files** are written directly into the container's writable layer.
- **Modifications** to an existing image-layer file trigger a **copy-up**: the file is copied into the writable layer first, then modified there, leaving the underlying image layer untouched.
- **Deletions** of an image-layer file do not remove it from the read-only image; instead, a **whiteout** entry is recorded in the writable layer to hide it from the merged view.

You can observe writable-layer changes at any time without touching internal storage directories by using:
- `docker diff <container>` (`A` = added, `C` = changed, `D` = deleted)
- `docker ps -s` (shows `virtual` total size vs. writable `size`)

## Lab Tasks

- [Inspect Container Filesystem Layers](lab:dkr-inspect-container-filesystem-layers)
- [Examine Copy-on-Write Behavior](lab:dkr-examine-copy-on-write-behavior)
- [Measure Container Writable Layer Growth](lab:dkr-measure-container-writable-layer-growth)
- [Compare Image and Container Filesystem Layers](lab:dkr-compare-image-and-container-filesystem-layers)

