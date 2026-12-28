# Development Workflow Integration

An effective Compose development workflow brings all the pieces together into a repeatable project layout that any developer on a team can clone and run with a single command.

---

## Anatomy of a Reusable Compose Development Setup

A clean repository separates **shared baseline definitions** from **developer-oriented overrides**:

```text
my-project/
├── compose.yaml               # Shared base services, networks, and named volumes
├── compose.override.yaml      # Automatic local dev overrides (bind mounts, debug ports, dev env)
├── .env.example               # Documented default environment variables
├── src/                       # Local application source mounted into the dev container
└── README.md
```

When a developer runs `docker compose up -d`:

1. Docker Compose automatically merges `compose.yaml` + `compose.override.yaml`.
2. Application source code in `./src` is bind-mounted into the running container for instant iteration.
3. Backing services (such as a local database or cache) use named volumes so state survives container restarts and recreations.
4. Developers can inspect logs (`docker compose logs`), execute tools (`docker compose exec`), or reset the environment (`docker compose down -v`) without touching the base configuration.

---

## Keeping Workflows Team-Friendly

- **Avoid host-specific absolute paths:** Always use relative paths like `./src:/usr/share/nginx/html` so the setup works identically on every teammate's machine.
- **Keep `compose.yaml` clean:** Put production-neutral defaults in `compose.yaml` and development-only mounts, debug ports, and `APP_ENV=development` variables in `compose.override.yaml`.
- **Verify merged output:** Run `docker compose config` whenever updating overrides to confirm ports, volumes, and environment variables resolve as expected.

---

## Lab Tasks

- **Build Reusable Compose Development Workflow** (`dkr-build-reusable-compose-development-workflow`) — Assemble a complete, reusable development setup with a base `compose.yaml`, automatic `compose.override.yaml`, source bind mount, persistent named volume for a backing store, and live verification.

