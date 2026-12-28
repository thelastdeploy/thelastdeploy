# Swarm Security and Access Control

Docker Swarm secures cluster communication by default with **mutual TLS (mTLS)**:
- Every node receives a signed TLS certificate encoding its node ID and role (`swarm-manager` or `swarm-worker`).
- The Swarm Root CA automatically rotates node certificates on a configurable schedule (`docker swarm update --cert-expiry`).
- Join tokens can be rotated independently for workers and managers (`docker swarm join-token --rotate worker|manager`).
- Enabling **autolock** (`docker swarm update --autolock=true`) encrypts the Raft log and TLS keys at rest with a manager unlock key.

## Lab Tasks

- [Audit Swarm Node Certificates](lab:dkr-audit-swarm-node-certificates)
- [Configure Swarm Certificate Rotation](lab:dkr-configure-swarm-certificate-rotation)
- [Restrict Swarm Manager Access](lab:dkr-restrict-swarm-manager-access)
- [Audit Swarm Secrets Handling](lab:dkr-audit-swarm-secrets-handling)

