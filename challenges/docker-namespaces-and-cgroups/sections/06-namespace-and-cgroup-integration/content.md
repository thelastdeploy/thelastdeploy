# Namespace and Cgroup Integration

Every running container sits at the intersection of its **namespace set** (`/proc/<pid>/ns/*`) and its **cgroup path** (`/proc/<pid>/cgroup`).

By inspecting both together, you can prove:

- Which processes share a network or PID namespace (for example, sidecars or `--network=container:...`).
- Which cgroup enforces CPU, memory, and PID limits on all processes spawned inside that container (`docker exec` processes enter **both** the container's namespaces and its cgroup).

---

## Lab Tasks

- [Map Container to Kernel Isolation Boundaries](lab:dkr-map-container-to-kernel-isolation-boundaries)
- [Correlate Container Processes with Cgroups](lab:dkr-correlate-container-processes-with-cgroups)
- [Investigate Container Isolation Properties](lab:dkr-investigate-container-isolation-properties)
