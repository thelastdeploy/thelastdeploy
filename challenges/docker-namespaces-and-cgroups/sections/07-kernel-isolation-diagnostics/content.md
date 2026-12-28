# Kernel Isolation Diagnostics

In production container environments, kernel isolation failures rarely announce themselves with a clean error message. Instead, they surface as subtle anomalies: a container unexpectedly sees host processes, a service is killed without an application-level exception, or resource metrics diverge from configured container limits.

This section brings together namespace and cgroup inspection techniques into a structured diagnostic workflow so you can investigate container isolation configurations and produce clear, reproducible evidence.

## Diagnostic Workflow for Container Isolation

When auditing or troubleshooting a running container's kernel isolation boundaries, inspect both halves of the isolation model systematically:

1. **Resolve the runtime PID**
   Use `docker inspect --format '{{.State.Pid}}'` to find the container's init process PID on the host. Without the host PID, you cannot correlate Docker's configuration with `/proc` and cgroup state.

2. **Verify namespace boundaries**
   Compare `/proc/<pid>/ns/*` inode links against `/proc/1/ns/*` (or the host shell's `/proc/$$/ns/*`).
   - Isolated namespaces have distinct `type:[inode]` identifiers.
   - Shared namespaces (such as `--network host` or `--pid host`) match the host inode.

3. **Verify cgroup membership and version**
   Read `/proc/<pid>/cgroup` to determine the container's cgroup path:
   - In **cgroups v2** (unified hierarchy), a single line starting with `0::` gives the relative path under `/sys/fs/cgroup`.
   - In **cgroups v1** (legacy hierarchy), separate controller lines (`memory`, `cpu`, `pids`, etc.) map to `/sys/fs/cgroup/<controller>/<path>`.

4. **Cross-check configured limits against kernel files**
   Compare `docker inspect` `HostConfig` fields (`Memory`, `NanoCpus`, `CpuQuota`, `PidsLimit`) against the actual kernel interface files (`memory.max` / `memory.limit_in_bytes`, `cpu.max` / `cpu.cfs_quota_us`, `pids.max`) and accounting counters (`memory.current` / `memory.usage_in_bytes`, `memory.events` / `memory.oom_control`).

## Common Diagnostic Pitfalls

- **Assuming cgroups v1 or v2 paths statically**: Always detect whether `/sys/fs/cgroup/cgroup.controllers` exists (v2) before reading controller files.
- **Confusing container PID 1 with host PID**: Inside the container, the main process is PID `1`, but on the host it has a unique PID in the host PID namespace.
- **Ignoring cgroup delegation and parent limits**: A container's effective limit can also be constrained by an ancestor cgroup (common in Docker-in-Docker or rootless setups).

## Lab Tasks

- [Diagnose Container Namespace Configuration](lab:dkr-diagnose-container-namespace-configuration)
- [Investigate Cgroup Resource Accounting](lab:dkr-investigate-cgroup-resource-accounting)
- [Generate Container Kernel Isolation Report](lab:dkr-generate-container-kernel-isolation-report)

