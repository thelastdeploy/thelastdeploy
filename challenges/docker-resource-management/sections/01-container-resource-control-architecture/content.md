# Container Resource Control Architecture

By default, a Docker container runs with **no CPU, memory, or PID limits**—it can consume as much host CPU, RAM, and process table entries as the host kernel allows. In multi-tenant or production environments, one runaway container can starve neighboring services or trigger host-wide Out-Of-Memory (OOM) kills.

Docker prevents noisy-neighbor resource exhaustion by configuring **Linux control groups (cgroups)** for each container.

---

## Resource Dimensions Controlled by Docker

| Dimension | Primary Docker Flags | Underlying Kernel Control |
| :--- | :--- | :--- |
| **CPU** | `--cpus`, `--cpu-shares`, `--cpuset-cpus` | CFS bandwidth quota (`cpu.max`), relative weight, CPU affinity |
| **Memory & Swap** | `--memory`, `--memory-swap`, `--memory-reservation` | `memory.max`, `memory.swap.max`, `memory.low` |
| **Processes** | `--pids-limit` | `pids.max` (prevents fork bombs) |
| **Block I/O** | `--blkio-weight`, `--device-read-bps`, `--device-write-bps` | `io.weight` / `io.max` (depends on kernel & storage driver) |

---

## Hard Limits vs. Soft Weights

- **Hard limits** (e.g., `--cpus=0.5`, `--memory=64m`, `--pids-limit=32`) are enforced even when the host is otherwise idle.
- **Soft weights/reservations** (e.g., `--cpu-shares=512`, `--memory-reservation=32m`) only take effect under **contention**, when multiple containers compete for scarce CPU or memory.

