## DNS Fundamentals in Container Networks

Container IP addresses are dynamically allocated by Docker's IPAM driver and can change every time a container is recreated. Hardcoding container IPs in application configs breaks as soon as a container restarts or scales.

---

## 1. Why Service Discovery Needs DNS

Instead of IP addresses, containerized services reference each other by **service name** or **container name** (for example, `http://api-service` or `postgres:5432`).

On user-defined Docker networks, `dockerd` runs an **embedded DNS server** at `127.0.0.11` inside the host daemon and automatically updates DNS records as containers join, leave, or are recreated on a network.

---

## 2. Resolution Flow

1. A container queries `127.0.0.11` (configured in its `/etc/resolv.conf`).
2. If the name matches a container name or network alias on the **same** user-defined network, Docker's embedded DNS returns the container's IP immediately.
3. Otherwise, Docker forwards the query to the configured upstream DNS servers (or the host's resolvers).

