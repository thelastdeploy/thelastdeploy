# Swarm Architecture and Control Plane

**Docker Swarm** is the native clustering and orchestration engine built directly into Docker Engine. Rather than requiring external control-plane daemons, Swarm turns a group of Docker hosts into a single virtual cluster.

## Control Plane vs. Data Plane

| Component | Role |
| :--- | :--- |
| **Manager Nodes** | Maintain cluster state in a distributed **Raft** consensus store, schedule tasks, and serve the Swarm API |
| **Worker Nodes** | Execute assigned container **tasks** and report task state back to managers |
| **Services & Tasks** | A **service** defines desired state (image, replicas, constraints, update policy); a **task** is an individual scheduled container instance |
| **Ingress Routing Mesh** | Routes published service ports on any node to an active task replica across the cluster |

> [!NOTE]
> Single-node Swarm clusters are ideal for practicing initialization, service lifecycle, scaling, rolling updates, secrets, and configs. Multi-node placement, Raft leader election, and quorum failover require multiple disposable nodes; labs in this module detect node count rather than performing destructive quorum experiments on a single-node cluster.

