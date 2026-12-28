# Swarm Overlay Network Lifecycle

Overlay networks are created with `docker network create --driver overlay` on a Swarm manager node. By default:
- `Scope` is **`swarm`** (not `local`).
- Only **Swarm services** (`docker service create`) can attach to a non-attachable overlay network.
- Passing `--attachable` allows standalone `docker run` containers to join the overlay network alongside Swarm services.
- Custom `--subnet` and `--gateway` flags control IPAM allocation for the overlay address space.

## Lab Tasks

- [Create Swarm Overlay Network](lab:dkr-create-swarm-overlay-network)
- [Inspect Overlay Network Configuration](lab:dkr-inspect-overlay-network-configuration)
- [Create Attachable Overlay Network](lab:dkr-create-attachable-overlay-network)
- [Manage Overlay Network Subnets](lab:dkr-manage-overlay-network-subnets)

