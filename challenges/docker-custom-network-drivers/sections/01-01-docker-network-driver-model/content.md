## Docker Network Driver Model

Docker's networking subsystem is pluggable through **network drivers**. Each driver implements a different level of isolation, routing, and multi-host reachability.

---

## 1. Built-In Network Drivers

| Driver | Scope | Primary Use Case |
| :--- | :--- | :--- |
| `bridge` | `local` | Default isolated virtual switch on a single host |
| `host` | `local` | Share the host network namespace directly (no NAT overhead) |
| `none` | `local` | Disable all networking except loopback (`lo`) |
| `macvlan` | `local` | Assign each container its own MAC address on a physical/parent interface |
| `ipvlan` | `local` | Share the parent MAC address across containers (avoids switch MAC limits) |
| `overlay` | `swarm` | Multi-host encrypted/VXLAN networking across Swarm nodes |

---

## 2. Inspecting Available Drivers

You can view active networks and their drivers/scopes with:

```bash
docker network ls
```

And see all registered network plugins/drivers on the daemon with:

```bash
docker info --format '{{.Plugins.Network}}'
```

