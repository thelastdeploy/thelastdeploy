# Resource Monitoring and Capacity Planning

Once containers run with explicit CPU, memory, and PID bounds, operators continuously monitor utilization and right-size limits so hosts remain stable without over-provisioning.

---

## Monitoring Multiple Containers

```bash
docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.PIDs}}"
```

Comparing `MemUsage` against `MemLimit` reveals whether a service is approaching its ceiling (`OOMKilled` risk) or wasting reserved capacity.

---

## Capacity Planning in Docker Compose

In `compose.yaml`, you can define consistent resource budgets per service under `deploy.resources.limits` and `pids_limit`:

```yaml
services:
  api:
    image: alpine:3.18.5
    pids_limit: 64
    deploy:
      resources:
        limits:
          cpus: "0.50"
          memory: 64M
        reservations:
          memory: 32M
```

---

## Lab Tasks

### Task 1: Monitor Container Resource Usage (`dkr-monitor-container-resource-usage`)

1. Start the lab:
   ```bash
   tld start dkr-monitor-container-resource-usage
   ```
2. Capture a formatted `docker stats --no-stream` report across `res-mon-a` and `res-mon-b` into `$HOME/res-labs/monitor/stats-summary.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Compare Container Resource Limits (`dkr-compare-container-resource-limits`)

1. Start the lab:
   ```bash
   tld start dkr-compare-container-resource-limits
   ```
2. Inspect `res-lim-1` and `res-lim-2` to identify which container has unlimited memory (`Memory=0`) and record its name in `$HOME/res-labs/compare-lim/unbounded.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Design Container Resource Allocation (`dkr-design-container-resource-allocation`)

1. Start the lab:
   ```bash
   tld start dkr-design-container-resource-allocation
   ```
2. Configure `$HOME/res-labs/capacity/compose.yaml` with `api` (`cpus: 0.5`, `mem_limit: 64m`, `pids_limit: 32`) and `worker` (`cpus: 0.25`, `mem_limit: 32m`, `pids_limit: 16`), and deploy the stack.
3. Validate your solution:
   ```bash
   tld check
   ```

