## Docker Installation Methods

Before installing Docker on a Linux server, you should understand the available installation paths and which packages make up a complete Docker Engine installation.

---

## 1. Official Docker Repository vs. Distro Packages

Most Linux distributions include a `docker.io` or `docker` package in their default OS repositories, but those packages are often outdated or packaged differently from upstream Docker.

For production and consistent lab environments, Docker recommends installing **Docker Engine** from Docker's official package repository (`download.docker.com`):

| Package | Role |
| :--- | :--- |
| `docker-ce` | The Docker Engine daemon (`dockerd`) and core runtime integration |
| `docker-ce-cli` | The `docker` command-line client |
| `containerd.io` | The containerd daemon and `runc` OCI runtime |
| `docker-compose-plugin` | The `docker compose` CLI v2 plugin |

---

## 2. Other Installation Methods

- **Convenience script (`get.docker.com`)**: Downloads and configures the official Docker repository automatically. Useful for quick dev machines, but **not recommended for production** because it runs remote shell scripts as `root` without pinning versions.
- **Static binaries**: Extracting `dockerd` and `docker` tarballs manually. Useful for air-gapped environments, but you must write your own `systemd` unit files and manage upgrades manually.
- **Docker Desktop**: Intended for macOS, Windows, and developer workstations; on Linux servers, **Docker Engine (`docker-ce`)** is the standard.

---

## 3. Repository Setup on Ubuntu / Debian

The official APT installation flow follows four steps:

1. Install prerequisites (`ca-certificates`, `curl`, `gnupg`).
2. Add Docker's official GPG key to `/etc/apt/keyrings/` or `/usr/share/keyrings/`.
3. Add the `download.docker.com` APT source to `/etc/apt/sources.list.d/docker.list`.
4. Run `apt-get update` and install `docker-ce`, `docker-ce-cli`, `containerd.io`, and `docker-compose-plugin`.

