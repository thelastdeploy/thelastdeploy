# Swarm Secrets and Configs

Swarm provides first-class cluster objects for sensitive data (**secrets**) and non-sensitive configuration files (**configs**).

## Secrets vs. Configs

| Feature | Swarm Secrets | Swarm Configs |
| :--- | :--- | :--- |
| **Storage in Raft** | Encrypted at rest in Raft log | Stored in Raft log |
| **Default mount path** | `/run/secrets/<name>` (in-memory tmpfs) | `/<name>` (or custom `target`) |
| **Inspection** | `docker secret inspect` never exposes secret value | `docker config inspect` can decode config data |
| **Immutability** | Immutable once created (rotate by creating a new versioned object) | Immutable once created |

## Lab Tasks

- [Create and Manage Swarm Secrets](lab:dkr-create-and-manage-swarm-secrets)
- [Consume Secrets in Swarm Services](lab:dkr-consume-secrets-in-swarm-services)
- [Deploy Services with Swarm Configs](lab:dkr-deploy-services-with-swarm-configs)

