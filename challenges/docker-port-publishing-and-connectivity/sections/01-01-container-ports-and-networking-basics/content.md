## Container Ports and Networking Basics

Each Docker container runs in its own isolated **network namespace** with its own virtual Ethernet interface (`eth0`), IP address, and port space. By default, services listening inside a container are **not** reachable from outside the host—or even via `localhost` on the host—unless you explicitly **publish** a port.

---

## 1. `EXPOSE` vs. `-p` (`--publish`)

- **`EXPOSE 80`** (in a `Dockerfile`): Purely metadata documenting which port the application listens on inside the container. It does **not** open any port on the host.
- **`-p 8080:80`** (on `docker run`): Instructs Docker to listen on host port `8080` and forward traffic to port `80` inside the container.

---

## 2. How Published Ports Work

When you run `docker run -d -p 8080:80 nginx:alpine`, Docker configures:

1. NAT/forwarding rules in `iptables` (and `docker-proxy` where needed).
2. A mapping in the container's `NetworkSettings.Ports` metadata (`80/tcp -> HostPort 8080`).

