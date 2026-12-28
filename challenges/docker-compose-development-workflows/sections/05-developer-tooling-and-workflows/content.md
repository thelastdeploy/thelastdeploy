# Developer Tooling and Workflows

A common pattern in modern local development is running the **application process** directly on your host workstation (using your IDE, debugger, and local language runtime) while running **backing dependencies**—such as databases, caches, and message brokers—inside Docker Compose.

---

## Running Development Dependencies with Compose

When you only need backing services running:

```bash
# Start only the cache and db services in the background
docker compose up -d cache db
```

Because Compose publishes the ports you declare in `ports:`, your host-side application or CLI tools can connect to `localhost:<port>`, while containerized services connect to each other over the Compose network by service name.

To inspect which dependency services are running and reachable:

```bash
docker compose ps
docker compose logs -f db
```

---

## Configuring a Local Development Database

Local development databases should preserve data across normal container restarts (`docker compose stop` / `docker compose up -d`), while remaining isolated per project:

```yaml
services:
  dev-db:
    image: alpine:3.18.5
    volumes:
      - dev_db_data:/var/lib/devdb
    environment:
      DEV_DB_NAME: app_dev
      DEV_DB_USER: devuser

volumes:
  dev_db_data:
```

Using a **named volume** (`dev_db_data`) ensures:

1. Recreating the `dev-db` container (`docker compose up -d --force-recreate`) does not wipe your local seed data.
2. Host filesystem permission differences do not break database file ownership.
3. The database state can be reset cleanly whenever you want a fresh start.

---

## Resetting the Development Environment

Over time, local volumes, stale containers, and orphaned services accumulate. Knowing how to reset an environment **safely and predictably** is essential:

```bash
# Stop and remove containers and networks, but KEEP named volumes (data preserved)
docker compose down

# Stop and remove containers, networks, AND named volumes (full data reset)
docker compose down -v --remove-orphans
```

| Command | Containers & Networks | Named Volumes | Use Case |
| :--- | :--- | :--- | :--- |
| `docker compose restart` | Kept (restarted) | Kept | Reload config or recover hung process |
| `docker compose down` | Removed | Kept | Cleanly stop stack while keeping DB data |
| `docker compose down -v --remove-orphans` | Removed | Removed | Reset environment to a clean slate |

---

## Lab Tasks

- **Run Development Dependencies with Compose** (`dkr-run-development-dependencies-with-compose`) — Start only the backing dependency services (`cache` and `queue`) without starting the `app` service, and verify they are running.
- **Configure Local Development Database** (`dkr-configure-local-development-database`) — Configure a local development database service with a named volume and environment variables, then verify data persists across container recreation.
- **Reset Development Environment** (`dkr-reset-development-environment`) — Perform a full environment reset with `docker compose down -v` and bring the stack back up cleanly so seed state is regenerated.

