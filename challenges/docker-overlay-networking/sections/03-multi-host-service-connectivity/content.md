# Multi-Host Service Connectivity

When Swarm services attach to an overlay network, Docker configures virtual IPs (VIPs) or DNS round-robin (`dnsrr`) endpoints so services can discover and reach each other across hosts by service name.

## Endpoint Modes: `vip` vs. `dnsrr`

| Mode | DNS Behavior | Traffic Path |
| :--- | :--- | :--- |
| **`vip`** (default) | Resolves service name to a single Virtual IP | Kernel IPVS load-balances across all task IPs |
| **`dnsrr`** | Resolves service name directly to all task IPs | Client connects directly to task IPs |

> [!NOTE]
> Genuine cross-host overlay traffic requires **at least 2 Swarm nodes** (`docker node ls`). In single-node sandbox environments (`1` Swarm node), you can still create Swarm services, inspect VIPs/endpoints, and verify DNS resolution, while detecting and reporting that the cluster is single-node.

## Lab Tasks

- [Connect Services Across Overlay Network](lab:dkr-connect-services-across-overlay-network)
- [Compare Overlay Service Endpoints](lab:dkr-compare-overlay-service-endpoints)
- [Test Cross-Node Service Discovery](lab:dkr-test-cross-node-service-discovery)
- [Inspect Overlay Network Endpoints](lab:dkr-inspect-overlay-network-endpoints)

