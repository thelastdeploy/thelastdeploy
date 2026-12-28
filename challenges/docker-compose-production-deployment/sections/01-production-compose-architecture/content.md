# Production Compose Architecture

Docker Compose is widely used not only for local development, but also for **single-host production deployments**—such as internal services, edge appliances, small-to-medium web workloads, and dedicated VM deployments where Kubernetes or Swarm would add unnecessary operational overhead.

---

## Development vs. Production Compose Posture

| Dimension | Local Development | Single-Host Production |
| :--- | :--- | :--- |
| **Image sourcing** | `build:` from local source + bind mounts | Pre-built, immutable versioned images (`image: ...:1.2.0`) |
| **Override files** | Implicit `compose.override.yaml` auto-merged | Explicit `-f compose.yaml -f compose.prod.yaml` |
| **Restart behavior** | Default `no` (manual restarts) | `restart: unless-stopped` or `always` |
| **Network exposure** | Many service ports bound to `0.0.0.0` | Internal networks (`internal: true`); only edge proxy exposes ports |
| **Sensitive config** | Local `.env` values | File-based `secrets:` mounted at `/run/secrets/` (with strict host permissions) |
| **Health & readiness** | Optional | Mandatory `healthcheck:` + `service_healthy` dependencies |

---

## Scope and Operational Boundaries

Single-host Docker Compose production operation provides:

- Deterministic service topologies, restart policies, resource limits, and health-gated startup.
- Clean separation between an **edge proxy** (handling public HTTP/TLS termination) and **internal backend/database networks**.

However, Compose is **not** a multi-node orchestrator or transactional deployment engine:

- Rolling back an upgrade requires explicitly deploying the previous versioned image tag and configuration—Compose does not maintain automatic rollback history.
- File-based `secrets:` in standalone Compose mount host files into `/run/secrets/`, which is far safer than `environment:` variables, though it does not replace an enterprise KMS or dynamic secrets manager.

