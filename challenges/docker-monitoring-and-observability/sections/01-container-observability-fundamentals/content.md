# Container Observability Fundamentals

Running containers in production requires knowing **what** a workload is doing right now and **why** it degraded when something goes wrong.

---

## Monitoring vs. Observability

- **Monitoring** answers *known* questions: "Is CPU above 80%?", "Is the HTTP healthcheck passing?", "How many containers are running?"
- **Observability** lets you investigate *unknown* failures by correlating **metrics**, **logs**, **healthcheck history**, and **container state metadata**.

---

## Core Container Telemetry Signals

| Signal | What It Measures | Docker / Ecosystem Source |
| :--- | :--- | :--- |
| **Resource Metrics** | CPU %, memory usage, network I/O, block I/O, PIDs | `docker stats`, cgroups, cAdvisor, Prometheus |
| **Health Signals** | Periodic probe exit codes and failure streaks | `HEALTHCHECK` (`State.Health`), `docker events` |
| **Process & State** | Active processes, exit codes, OOM flags, restarts | `docker top`, `docker inspect` |
| **Logs** | Application `stdout`/`stderr` event streams | `docker logs`, logging drivers |

---

## Scope in This Module

Resource *limits* (`--cpus`, `--memory`, `--pids-limit`) are covered in `docker-resource-management`, and log *delivery/rotation* is covered in `docker-logging-drivers`. Here, we focus on **observing, collecting, visualizing, and diagnosing** container health and performance signals.

