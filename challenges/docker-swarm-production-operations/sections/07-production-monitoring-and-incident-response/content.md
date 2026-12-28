# Production Monitoring and Incident Response

When a production Swarm cluster experiences service degradation or node pressure, a structured triage workflow prevents guesswork:

1. **Cluster & Quorum Health**: Check `docker info --format '{{.Swarm.LocalNodeState}}'` and `docker node ls` (Ready, Active, Manager Reachability).
2. **Service Convergence**: Check `docker service ls` for services where running replicas < desired replicas (`0/2`, `1/3`), then inspect `docker service ps --no-trunc <svc>` for task errors (`No suitable node`, non-zero exit codes, OOM kills).
3. **Node Resource Pressure**: Inspect `docker stats --no-stream`, `df -h`, and node memory/CPU reservations.
4. **Incident Review**: Document root cause, remediation, and preventive guardrails.

## Lab Tasks

- [Audit Swarm Cluster Health](lab:dkr-audit-swarm-cluster-health)
- [Investigate Swarm Service Degradation](lab:dkr-investigate-swarm-service-degradation)
- [Diagnose Swarm Node Resource Pressure](lab:dkr-diagnose-swarm-node-resource-pressure)
- [Perform Swarm Production Incident Review](lab:dkr-perform-swarm-production-incident-review)

