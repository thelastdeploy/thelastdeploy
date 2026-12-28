# Cgroups v1 and v2 Architecture

Linux **Control Groups (cgroups)** have two major versions in production:

| Feature | Cgroups v1 (Legacy) | Cgroups v2 (Unified) |
| :--- | :--- | :--- |
| **Hierarchy** | Separate mount per controller (`/sys/fs/cgroup/memory`, `/sys/fs/cgroup/cpu`) | Single unified tree at `/sys/fs/cgroup` |
| **Detection** | `cgroup2fs` absent; per-controller subdirectories exist | `/sys/fs/cgroup/cgroup.controllers` exists (`stat -fc %T /sys/fs/cgroup` = `cgroup2fs`) |
| **Rootless support** | Limited (no safe delegation) | Full safe delegation via systemd |

---

## Inspecting Cgroup Controllers

On cgroups v2:

```bash
cat /sys/fs/cgroup/cgroup.controllers
# Example: cpuset cpu io memory hugetlb pids rdma misc
```

On cgroups v1, active controllers are listed in `/proc/cgroups` and mounted individually under `/sys/fs/cgroup/<controller>`.

---

## Lab Tasks

- [Identify Active Cgroup Version](lab:dkr-identify-active-cgroup-version)
- [Inspect Cgroup v2 Hierarchy](lab:dkr-inspect-cgroup-v2-hierarchy)
- [Examine Cgroup Controller Availability](lab:dkr-examine-cgroup-controller-availability)
- [Compare Cgroup v1 and v2 Layouts](lab:dkr-compare-cgroup-v1-and-v2-layouts)
