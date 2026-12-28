# Swarm Service Lifecycle and Inspection

Operating Swarm services in production requires continuous visibility into task states, desired vs. actual replica convergence, and safe configuration updates.

## Useful Lifecycle Commands

- `docker service ps <svc>`: Shows active and historical tasks (including `Shutdown` tasks from previous updates).
- `docker service logs <svc>`: Aggregates logs across all tasks of a service.
- `docker service update`: Modifies image, environment, published ports, mounts, or resource limits in place.
- `docker service rm <svc>`: Removes a service and terminates all of its tasks.

## Lab Tasks

- [Inspect Swarm Service Tasks](lab:dkr-inspect-swarm-service-tasks)
- [Update Swarm Service Configuration](lab:dkr-update-swarm-service-configuration)
- [Remove and Redeploy Swarm Services](lab:dkr-remove-and-redeploy-swarm-services)
- [Monitor Swarm Service Convergence](lab:dkr-monitor-swarm-service-convergence)

