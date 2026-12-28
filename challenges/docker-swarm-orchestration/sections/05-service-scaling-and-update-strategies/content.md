# Service Scaling and Update Strategies

Swarm supports declarative horizontal scaling and controlled rolling updates with automatic or manual rollback.

## Key Operations

- **Scaling**: `docker service scale <svc>=<N>` adjusts desired replica count without recreating the service.
- **Rolling updates**: `--update-parallelism`, `--update-delay`, `--update-failure-action (pause|continue|rollback)`, and `--update-order (stop-first|start-first)`.
- **Rollback**: `docker service rollback <svc>` reverts to `PreviousSpec` while preserving update history in `.UpdateStatus`.

## Lab Tasks

- [Scale Swarm Service Replicas](lab:dkr-scale-swarm-service-replicas)
- [Configure Swarm Rolling Updates](lab:dkr-configure-swarm-rolling-updates)
- [Rollback Swarm Service Update](lab:dkr-rollback-swarm-service-update)
- [Inspect Swarm Service Update Status](lab:dkr-inspect-swarm-service-update-status)

