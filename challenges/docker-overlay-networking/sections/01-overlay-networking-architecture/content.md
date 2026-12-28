# Overlay Networking Architecture

An **overlay network** creates a distributed Layer 2 virtual network across multiple Docker hosts on top of their existing Layer 3 underlay network. Containers on different physical or virtual hosts can communicate as if they were plugged into the same local switch.

## VXLAN, VNI, Control Plane, and Data Plane

Docker's `overlay` network driver relies on two distinct planes:

| Plane | Protocol / Port | Purpose |
| :--- | :--- | :--- |
| **Control Plane** | Gossip (`7946/tcp`, `7946/udp`) | Distributes peer node IP, container MAC/IP mappings, and service VIPs across Swarm nodes |
| **Data Plane** | VXLAN (`4789/udp`) | Encapsulates Layer 2 Ethernet frames inside UDP packets with a 24-bit **VNI** (VXLAN Network Identifier) |
| **Encrypted Data Plane** | IPsec (`ESP`, protocol `50`) | Optional AES-GCM encryption when `--opt encrypted` is set on the overlay network |

## Swarm Prerequisites and Lab Scope

Overlay networks require **Docker Swarm mode** (`docker swarm init`) so the Swarm control plane can manage distributed network state and VXLAN tunnel endpoints (VTEPs).

- **Single-node environments** (`1` Swarm node) can create, inspect, encrypt, and attach Swarm services or standalone containers to overlay networks.
- **Multi-host traffic** requires two or more Swarm nodes. Multi-host labs in this module explicitly inspect `docker node ls` to report whether cross-node connectivity is live or running in a single-node environment.

