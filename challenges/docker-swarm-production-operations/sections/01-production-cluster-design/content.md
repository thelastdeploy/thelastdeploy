# Production Cluster Design

Running Docker Swarm in production requires designing for **fault isolation**, **quorum stability**, and **predictable recovery** rather than just getting services started.

## Production Design Principles

- **Dedicated Managers**: Run `3` or `5` managers (never an even number like `2` or `4`, which lowers or adds no fault tolerance while increasing Raft write latency).
- **Manager Availability**: In larger clusters, set manager nodes to `Drain` availability so application workloads run exclusively on worker nodes and cannot starve the Raft control plane of CPU or memory.
- **Spread Across Failure Domains**: Place managers across separate racks, availability zones, or physical hosts.
- **Auto-Lock & Backups**: Enable Swarm auto-lock (`--autolock`) and back up `/var/lib/docker/swarm` regularly so Raft state can be restored cleanly after catastrophic quorum loss.

> [!IMPORTANT]
> Recovery and failure exercises in this module run inside isolated disposable `tld-dind` sandboxes and inspect cluster topology dynamically — never run destructive quorum or `--force-new-cluster` commands against a live production Swarm.

