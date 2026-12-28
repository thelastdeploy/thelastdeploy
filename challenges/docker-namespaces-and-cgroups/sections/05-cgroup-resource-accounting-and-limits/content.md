# Cgroup Resource Accounting and Limits

When you pass `--cpus`, `--memory`, or `--pids-limit` to `docker run`, Docker translates those flags into kernel cgroup interface files:

| Docker Flag | Cgroup v2 File | Cgroup v1 File |
| :--- | :--- | :--- |
| `--cpus=0.5` | `cpu.max` (`50000 100000`) | `cpu.cfs_quota_us` / `cpu.cfs_period_us` |
| CPU usage stats | `cpu.stat` (`usage_usec`) | `cpuacct.usage` |
| `--memory=64m` | `memory.max` (`67108864`) | `memory.limit_in_bytes` |
| Current RAM usage | `memory.current` | `memory.usage_in_bytes` |
| `--pids-limit=32` | `pids.max` (`32`) | `pids.max` (`32`) |

Because modern Docker uses **cgroup namespaces** (`CgroupnsMode: private`), inspecting `/sys/fs/cgroup/` **inside** a container shows that container's exact cgroup files directly.

---

## Lab Tasks

- [Inspect Cgroup CPU Accounting](lab:dkr-inspect-cgroup-cpu-accounting)
- [Inspect Cgroup Memory Statistics](lab:dkr-inspect-cgroup-memory-statistics)
- [Examine Cgroup PID Controller](lab:dkr-examine-cgroup-pid-controller)
- [Correlate Docker Limits with Cgroup Controls](lab:dkr-correlate-docker-limits-with-cgroup-controls)
