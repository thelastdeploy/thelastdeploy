# Cluster Initialization and Membership

A Docker host enters Swarm mode via `docker swarm init`, which creates a new single-node cluster with that host acting as the initial Raft **leader** manager.

## Key Cluster Operations

- `docker swarm init --advertise-addr <ip>`: Initializes the cluster and sets the IP advertised to joining nodes.
- `docker swarm join-token worker|manager`: Displays the join command and cryptographic token for adding nodes.
- `docker node ls`: Lists all cluster members, their status (`Ready`), availability (`Active`, `Pause`, `Drain`), and manager status (`Leader`, `Reachable`).
- `docker node update --availability <active|pause|drain> <node>`: Controls whether new tasks can be scheduled onto a node or existing tasks should be evacuated.

## Lab Tasks

- [Initialize Swarm Cluster](lab:dkr-initialize-swarm-cluster)
- [Configure Swarm Advertise Address](lab:dkr-configure-swarm-advertise-address)
- [Inspect Swarm Node Membership](lab:dkr-inspect-swarm-node-membership)
- [Manage Swarm Node Availability](lab:dkr-manage-swarm-node-availability)

