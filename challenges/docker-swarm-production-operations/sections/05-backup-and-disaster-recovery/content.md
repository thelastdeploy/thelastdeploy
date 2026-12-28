# Backup and Disaster Recovery

Swarm stores all cluster state (services, secrets, configs, networks, node certificates, and Raft logs) inside `/var/lib/docker/swarm` on manager nodes.

## Standard Backup & Restore Workflow

1. **Quiesce / Backup**: Stop `dockerd` on a non-leader manager (or snapshot the filesystem) and archive `/var/lib/docker/swarm` along with its SHA-256 checksum. If autolock is enabled, store the unlock key separately.
2. **Restore**: On a fresh manager host, stop `dockerd`, extract the backup into `/var/lib/docker/swarm`, start `dockerd`, and run `docker swarm init --force-new-cluster` to re-establish single-manager quorum before re-joining additional managers and workers.

> [!CAUTION]
> Always test backup extraction and integrity in an isolated scratch directory before touching a live manager's `/var/lib/docker/swarm`.

## Lab Tasks

- [Backup Swarm Manager State](lab:dkr-backup-swarm-manager-state)
- [Restore Swarm Manager State](lab:dkr-restore-swarm-manager-state)
- [Validate Swarm Backup Integrity](lab:dkr-validate-swarm-backup-integrity)
- [Practice Swarm Disaster Recovery](lab:dkr-practice-swarm-disaster-recovery)

