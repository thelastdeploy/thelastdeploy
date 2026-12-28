# Cluster Maintenance and Upgrades

Safe Swarm maintenance and Docker Engine upgrades follow a disciplined rolling sequence so workloads stay online and Raft quorum is never endangered:

1. **Back up manager state** before upgrading managers.
2. **Upgrade workers first**, one at a time (`drain` -> upgrade Docker Engine -> `active`), then **upgrade non-leader managers**, and finally the **leader manager**.
3. **Verify post-upgrade health**: Confirm every node is `Ready` and `Active`, manager reachability is `reachable`, and all services have converged.

## Lab Tasks

- [Drain Node for Swarm Maintenance](lab:dkr-drain-node-for-swarm-maintenance)
- [Reactivate Node After Maintenance](lab:dkr-reactivate-node-after-maintenance)
- [Plan Swarm Engine Upgrade](lab:dkr-plan-swarm-engine-upgrade)
- [Verify Swarm Cluster After Upgrade](lab:dkr-verify-swarm-cluster-after-upgrade)

