# High Availability and Failure Management

Understanding how Swarm reacts when a worker or manager becomes unavailable is critical for designing resilient production clusters.

- When a **worker node** is drained or goes down, Swarm marks its running tasks `Shutdown` and reschedules replacement tasks onto other available nodes.
- When a **manager node** fails, the cluster continues operating normally as long as a strict majority (`floor(N/2) + 1`) of managers remain healthy and reachable.
- If quorum is lost permanently, recovery requires initializing a new cluster from the surviving node's state (`docker swarm init --force-new-cluster`) or restoring from a Swarm state backup.

## Lab Tasks

- [Evaluate Swarm Manager HA Topology](lab:dkr-evaluate-swarm-manager-ha-topology)
- [Simulate Swarm Worker Unavailability](lab:dkr-simulate-swarm-worker-unavailability)
- [Recover Unavailable Swarm Worker](lab:dkr-recover-unavailable-swarm-worker)
- [Handle Swarm Manager Failure](lab:dkr-handle-swarm-manager-failure)

