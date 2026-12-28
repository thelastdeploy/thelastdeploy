## Network Driver Selection and Tradeoffs

Choosing the right Docker network driver is a tradeoff between **isolation**, **network performance**, **LAN integration**, and **multi-host scale**.

---

## 1. Driver Comparison Matrix

| Driver | Isolation | NAT Overhead | Multi-Host | Best Used When |
| :--- | :--- | :--- | :--- | :--- |
| `bridge` | High | Yes (iptables/NAT) | No | Default single-host apps and Compose stacks |
| `host` | Low (shared NS) | None | No | High-throughput proxies or host-level monitoring |
| `none` | Maximum | N/A | No | Offline batch jobs or untrusted code execution |
| `macvlan` | High | None | L2 LAN | Legacy apps needing a dedicated LAN IP & MAC |
| `ipvlan` | High | None | L2/L3 LAN | Large-scale LAN workloads where switch MAC limits apply |
| `overlay` | High | VXLAN encap | Yes (Swarm) | Multi-host Swarm services across nodes |

---

## 2. Key Operational Tradeoffs

- **`host` vs. `bridge`**: `host` eliminates NAT latency, but sacrifices port isolation—two containers cannot bind the same port, and `-p` flags are ignored.
- **`macvlan` vs. `ipvlan`**: `macvlan` gives each container a distinct MAC (which cloud/hypervisor vSwitches may drop unless promiscuous mode is enabled), whereas `ipvlan` shares the parent MAC.
- **`overlay`**: Requires Swarm mode and VXLAN UDP port `4789` open between cluster nodes.

