# Interactive Development and Debugging

Local development is rarely passive. Even with live reload and watch synchronization, developers routinely need to open interactive shells, run one-off commands, inspect environment variables, tail logs, and diagnose failing processes inside Compose-managed services.

---

## Running Interactive Services with `compose run`

`docker compose up` starts the full stack in the foreground or background. By contrast, `docker compose run` starts a **new one-off container** for a specific service, optionally with an interactive terminal (`-it` is enabled by default when attached to a TTY) and an overridden command.

```bash
# Start an interactive shell in the app service without leaving a leftover container
docker compose run --rm app sh

# Run a one-off check command using the service's image, network, and mounts
docker compose run --rm app printenv
```

Key behaviors of `docker compose run`:

- **Dependency startup:** By default, `run` starts any services listed in `depends_on` unless `--no-deps` is passed.
- **Port publishing:** Ports defined in `ports:` are **not** published by default during `run` (to avoid conflicts with already-running services) unless you pass `--service-ports`.
- **Container cleanup:** One-off containers remain in `Exited` state after exiting unless you pass `--rm`.

---

## Executing Commands in Running Services with `compose exec`

When a service is already running via `docker compose up -d`, use `docker compose exec` to run a command inside that **existing** container:

```bash
# Run a diagnostic command in the running web container
docker compose exec web wget -qO- http://localhost:80/

# Open an interactive shell inside the running worker container
docker compose exec worker sh
```

| Command | Target | Starts New Container? | Publishes Service Ports? |
| :--- | :--- | :--- | :--- |
| `docker compose exec <service> <cmd>` | Already-running service container | No | N/A (uses running container) |
| `docker compose run --rm <service> <cmd>` | Fresh one-off service container | Yes | Only with `--service-ports` |

> [!TIP]
> In automated scripts or CI pipelines where no TTY is attached, pass `-T` to `docker compose exec -T` or `docker compose run -T` to disable pseudo-TTY allocation.

---

## Debugging Applications Inside Compose Services

When an application behaves unexpectedly inside a Compose service, combine Compose inspection commands to isolate configuration vs. runtime issues:

1. **Check service state and exit codes:**
   ```bash
   docker compose ps -a
   ```
2. **Inspect recent logs with timestamps:**
   ```bash
   docker compose logs --tail=50 -t app
   ```
3. **Verify environment, mounts, and network reachability from inside the container:**
   ```bash
   docker compose exec app env
   docker compose exec app ls -la /app
   docker compose exec app ping -c 1 db
   ```
4. **Test an entry command interactively** if a service crashes immediately on startup:
   ```bash
   docker compose run --rm --entrypoint sh app
   ```

---

## Lab Tasks

- **Run Interactive Development Service** (`dkr-run-interactive-development-service`) — Launch a one-off interactive task container using `docker compose run --rm` with the project's mounted workspace and verify its output.
- **Execute Development Commands in Compose** (`dkr-execute-development-commands-in-compose`) — Use `docker compose exec` to run development and inspection commands inside an already-running Compose service.
- **Debug Application Inside Compose Service** (`dkr-debug-application-inside-compose-service`) — Diagnose a misconfigured Compose development service using logs, environment inspection, and `compose exec`, then fix and verify the application.

