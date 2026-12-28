# VXLAN, MTU, and Network Requirements

VXLAN wraps every inner container Ethernet frame inside an outer **UDP + IP + Ethernet** header, adding **50 bytes** of encapsulation overhead (14B inner Eth + 8B VXLAN + 8B UDP + 20B IPv4 = 50 bytes).

## MTU Planning

- On a standard `1500`-byte underlay, an unencrypted overlay network should use `1450` bytes (or lower if the underlay itself is encapsulated, such as cloud VPCs at `1450` or `9000` jumbo frames).
- You can set a custom MTU on an overlay network using `--opt com.docker.network.driver.mtu=<value>`.
- If the overlay MTU exceeds `underlay_mtu - 50` (or `underlay_mtu - 50 - ipsec_overhead`), large packets either fragment or silently drop when Path MTU Discovery is blocked.

## Required Firewall Ports for Swarm Overlays

| Port / Protocol | Plane | Purpose |
| :--- | :--- | :--- |
| `2377/tcp` | Management | Cluster management & Raft control |
| `7946/tcp` & `7946/udp` | Control Plane | Node discovery & gossip |
| `4789/udp` | Data Plane | VXLAN overlay traffic |
| IP protocol `50` (`ESP`) | Encrypted Data Plane | IPsec when `--opt encrypted` is used |

## Lab Tasks

- [Inspect Overlay VXLAN Configuration](lab:dkr-inspect-overlay-vxlan-configuration)
- [Diagnose Overlay MTU Mismatch](lab:dkr-diagnose-overlay-mtu-mismatch)
- [Map Swarm Overlay Port Requirements](lab:dkr-map-swarm-overlay-port-requirements)

