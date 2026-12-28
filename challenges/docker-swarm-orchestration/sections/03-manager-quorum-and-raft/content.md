# Manager Quorum and Raft

Docker Swarm managers use the **Raft consensus algorithm** to keep cluster state consistent across manager nodes.

## Quorum and Fault Tolerance

A Raft cluster requires a **strict majority (quorum)** of managers to elect a leader and commit cluster state changes:

$$\text{Quorum} = \left\lfloor \frac{N}{2} \right\rfloor + 1, \qquad \text{Fault Tolerance} = \left\lfloor \frac{N - 1}{2} \right\rfloor$$

| Managers (`N`) | Quorum Needed | Max Manager Failures Tolerated |
| :---: | :---: | :---: |
| 1 | 1 | 0 (no HA) |
| 3 | 2 | 1 |
| 5 | 3 | 2 |
| 7 | 4 | 3 |

- Using an **odd** number of managers (`3` or `5`) maximizes fault tolerance per node without increasing quorum risk.
- A **single-node** Swarm has `Managers=1`, `Leader=true`, and `0` fault tolerance — sufficient for inspecting Raft manager status without destructive quorum experiments.

## Lab Tasks

- [Inspect Swarm Manager Status](lab:dkr-inspect-swarm-manager-status)
- [Observe Swarm Manager Leader Election](lab:dkr-observe-swarm-manager-leader-election)
- [Evaluate Swarm Manager Quorum](lab:dkr-evaluate-swarm-manager-quorum)

