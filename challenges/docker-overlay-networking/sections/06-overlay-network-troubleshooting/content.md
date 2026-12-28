# Overlay Network Troubleshooting

Overlay connectivity failures typically fall into one of four categories:

1. **Network attachment mismatch**: Two services are on different overlay networks or one was attached to a local `bridge` instead of the `overlay` network.
2. **Non-attachable overlay**: A standalone container attempts to join an overlay network created without `--attachable`.
3. **Peer / gossip desynchronization**: `.Peers` in `docker network inspect` is missing a remote node (often caused by blocked `7946/tcp+udp` or `4789/udp`).
4. **MTU / encryption / firewall drops**: Large packets fail across VXLAN (`4789/udp`) or IPsec ESP (`protocol 50`) is blocked between hosts.

## Lab Tasks

- [Diagnose Overlay Service Connectivity](lab:dkr-diagnose-overlay-service-connectivity)
- [Inspect Overlay Network Peer State](lab:dkr-inspect-overlay-network-peer-state)
- [Debug Overlay Network Traffic](lab:dkr-debug-overlay-network-traffic)
- [Recover from Overlay Network Failures](lab:dkr-recover-from-overlay-network-failures)

