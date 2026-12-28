# Service Deployment and Scheduling

Swarm schedules **tasks** onto eligible nodes based on service mode, placement constraints, and resource reservations.

## Service Modes & Scheduling Controls

| Control | Flag | Behavior |
| :--- | :--- | :--- |
| **Replicated mode** | `--mode replicated --replicas N` | Schedules `N` tasks across eligible nodes (default) |
| **Global mode** | `--mode global` | Runs exactly one task on every eligible node |
| **Placement constraint** | `--constraint 'node.role==manager'` | Restricts scheduling to nodes matching node attributes or custom labels |
| **Resource reservation** | `--reserve-memory 32m --reserve-cpu 0.25` | Ensures the scheduler only picks nodes with sufficient unreserved capacity |

## Lab Tasks

- [Create Replicated Swarm Service](lab:dkr-create-replicated-swarm-service)
- [Deploy Global Swarm Service](lab:dkr-deploy-global-swarm-service)
- [Configure Swarm Placement Constraints](lab:dkr-configure-swarm-placement-constraints)
- [Configure Swarm Resource Reservations](lab:dkr-configure-swarm-resource-reservations)
- [Inspect Swarm Task Scheduling](lab:dkr-inspect-swarm-task-scheduling)

