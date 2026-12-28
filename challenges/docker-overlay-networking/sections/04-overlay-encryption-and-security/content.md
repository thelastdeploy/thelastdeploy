# Overlay Encryption and Security

By default, Swarm **control-plane** gossip traffic is encrypted with TLS, but **data-plane** VXLAN traffic between containers on different hosts is **unencrypted** unless you explicitly enable IPsec encryption when creating the overlay network:

```bash
docker network create --driver overlay --opt encrypted secure-overlay
```

## How Overlay Encryption Works

- Passing `--opt encrypted` configures **IPsec ESP (IP protocol 50)** in transport mode between Swarm nodes for VXLAN packets (`4789/udp`).
- Swarm automatically rotates IPsec keys across manager/worker nodes.
- **Overhead & Firewall Requirements**:
  - IPsec adds encapsulation overhead, reducing effective payload MTU slightly compared to unencrypted VXLAN.
  - Firewalls between Swarm nodes must allow **IP protocol 50 (ESP)** in addition to `4789/udp`, `7946/tcp`, and `7946/udp`.

## Lab Tasks

- [Create Encrypted Overlay Network](lab:dkr-create-encrypted-overlay-network)
- [Verify Overlay Encryption Configuration](lab:dkr-verify-overlay-encryption-configuration)
- [Compare Encrypted and Unencrypted Overlays](lab:dkr-compare-encrypted-and-unencrypted-overlays)

