# Service Resilience and Capacity

Production Swarm services should be configured to handle crashes, failed deployments, and resource contention automatically:

- **Restart policy**: `--restart-condition (none|on-failure|any)`, `--restart-delay`, `--restart-max-attempts`, `--restart-window`.
- **Update failure policy**: `--update-failure-action (pause|continue|rollback)` and `--update-max-failure-ratio` protect against broken releases.
- **Capacity planning**: Compare node `.Description.Resources` (NanoCPUs and MemoryBytes) against aggregate service reservations.

## Lab Tasks

- [Configure Swarm Service Restart Policies](lab:dkr-configure-swarm-service-restart-policies)
- [Test Swarm Task Rescheduling](lab:dkr-test-swarm-task-rescheduling)
- [Configure Swarm Update Failure Policy](lab:dkr-configure-swarm-update-failure-policy)
- [Evaluate Swarm Cluster Capacity](lab:dkr-evaluate-swarm-cluster-capacity)

