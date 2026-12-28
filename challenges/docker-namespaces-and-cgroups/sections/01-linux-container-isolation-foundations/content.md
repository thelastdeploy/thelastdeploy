# Linux Container Isolation Foundations

There is no single `container` object in the Linux kernel. Instead, a container is a standard Linux process (or process tree) wrapped in two complementary kernel primitives:

1. **Linux Namespaces ("What you can see"):** Isolate global kernel resources so a process sees its own private PID table, network stack, mount table, hostname, IPC objects, user IDs, and cgroup root.
2. **Control Groups / cgroups ("How much you can use"):** Meter and limit CPU time, RAM/swap, PIDs, and block I/O across a process group.

---

## Kernel Primitives Behind `docker run`

| Docker Concept | Kernel Primitive |
| :--- | :--- |
| Container process tree (`PID 1`) | `pid` namespace |
| Container rootfs & mounts | `mnt` namespace + `overlayfs` + `pivot_root` |
| Container IP, `eth0`, `iptables` | `net` namespace + `veth` pair |
| Container hostname | `uts` namespace |
| `--cpus`, `--memory`, `--pids-limit` | `cgroups` (`cpu`, `memory`, `pids` controllers) |

