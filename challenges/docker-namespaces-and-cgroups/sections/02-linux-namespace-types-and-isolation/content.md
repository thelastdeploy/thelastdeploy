# Linux Namespace Types and Isolation

Every Linux process exposes its namespace memberships as symbolic links under `/proc/<pid>/ns/`:

| Namespace | Symlink | Isolates |
| :--- | :--- | :--- |
| Mount | `mnt` | Filesystem mount points |
| Process ID | `pid` | Process ID number space |
| Network | `net` | Network interfaces, routes, ports |
| IPC | `ipc` | System V IPC & POSIX message queues |
| UTS | `uts` | Hostname & NIS domain name |
| User | `user` | UIDs/GIDs & capabilities |
| Cgroup | `cgroup` | Cgroup root directory view |
| Time | `time` | `CLOCK_MONOTONIC` / `CLOCK_BOOTTIME` (kernel >= 5.6) |

Each symlink target looks like `pid:[4026532194]`, where the number in brackets is the **namespace inode ID**. Two processes sharing the same inode ID are in the same namespace.

---

## Lab Tasks

- [Inspect Linux Namespace Types](lab:dkr-inspect-linux-namespace-types)
- [Inspect Process Namespace Membership](lab:dkr-inspect-process-namespace-membership)
- [Compare Host and Container Namespaces](lab:dkr-compare-host-and-container-namespaces)
- [Inspect Container Namespace Identifiers](lab:dkr-inspect-container-namespace-identifiers)
