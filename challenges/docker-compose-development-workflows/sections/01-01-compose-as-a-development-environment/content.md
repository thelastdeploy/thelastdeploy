## Compose as a Development Environment

Docker Compose turns local development setup—databases, caches, debug ports, and source mounts—into a single declarative configuration so every developer runs the exact same stack with `docker compose up -d`.

---

## 1. Development vs. Production Concerns

- Keep `compose.yaml` focused on the core application topology.
- Layer local developer ergonomics—source bind mounts, `develop.watch` rules, debug ports, and verbose logging—into `compose.override.yaml` or `compose.dev.yaml`.

---

## 2. Bind Mounts vs. `develop.watch`

- **Bind mounts** (`./src:/app/src`) share host files directly with the container in real time.
- **`develop.watch`** (Compose v2.22+) actively watches host paths and performs `sync`, `rebuild`, or `sync+restart` actions—especially useful when you want to avoid host filesystem performance overhead or sync selectively while ignoring temporary files.

