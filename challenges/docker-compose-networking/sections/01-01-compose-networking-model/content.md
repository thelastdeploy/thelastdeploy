## Compose Networking Model

Docker Compose automatically wires multi-service applications into isolated project networks so services can communicate by **service name** without hardcoded IP addresses.

---

## 1. Default vs. Custom Compose Networks

- **No `networks:` declared**: Compose creates a single project-scoped bridge network named `<project>_default` and attaches every service to it.
- **Top-level `networks:` declared**: Compose creates each declared network (prefixed with `<project>_` unless `name:` is set) and attaches only the services that explicitly list it.

---

## 2. Managed vs. External Networks

- **Managed networks** are created on `docker compose up` and deleted on `docker compose down`.
- **External networks (`external: true`)** already exist on the Docker host (created via `docker network create` or another project). Compose attaches services to them without creating or deleting them.

