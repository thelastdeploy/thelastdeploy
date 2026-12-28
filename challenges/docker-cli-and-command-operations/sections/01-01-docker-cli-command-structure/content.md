## Docker CLI Command Structure

The Docker CLI follows a consistent **object-verb** (management command) hierarchy that makes it predictable across containers, images, volumes, networks, and system-wide operations.

---

## 1. Management Commands vs. Legacy Aliases

Modern Docker CLI commands are structured as:

```text
docker <management-object> <subcommand> [OPTIONS] [ARGS]
```

Examples of management objects:

| Management Command | Purpose | Legacy Top-Level Alias |
| :--- | :--- | :--- |
| `docker container ls` | List containers | `docker ps` |
| `docker container rm` | Remove containers | `docker rm` |
| `docker image ls` | List images | `docker images` |
| `docker image rm` | Remove images | `docker rmi` |
| `docker volume ls` | List volumes | — |
| `docker network ls` | List networks | — |
| `docker system df` | Show disk usage | — |

Both forms talk to the exact same Engine API endpoints. Using the explicit management commands (`docker container ...`, `docker image ...`, `docker volume ...`, `docker network ...`) makes scripts clearer and avoids ambiguity.

---

## 2. Discovering Flags with `--help`

Every level of the Docker CLI has built-in help:

```bash
docker --help
docker container --help
docker container run --help
```

Flag conventions:
- **Short flags** use a single dash and can be combined (`-d`, `-it`, `-p`).
- **Long flags** use two dashes (`--detach`, `--interactive`, `--tty`, `--publish`).
- **Boolean flags** default to `false` and become `true` when specified (e.g., `--rm`).

---

## 3. Global CLI Options

Global options appear **before** the subcommand:

- `docker --context <name> ps`: Target a specific Docker context.
- `docker -H unix:///var/run/docker.sock info`: Override the daemon endpoint.
- `docker --debug ...`: Enable debug output from the CLI.

