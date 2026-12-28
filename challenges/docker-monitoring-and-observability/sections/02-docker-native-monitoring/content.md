# Docker-Native Monitoring

Before deploying external monitoring agents, Docker's built-in CLI commands provide immediate visibility into container health, processes, and resource consumption.

---

## Essential Native Commands

```bash
# Single-shot CPU, memory, network, block I/O, and PIDs snapshot
docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.PIDs}}"

# List processes running inside a container from the host
docker top my-container

# Inspect structured runtime state and health status
docker inspect --format '{{.State.Status}} health={{.State.Health.Status}}' my-container
```

---

## Lab Tasks

### Task 1: Monitor Live Container Statistics (`dkr-monitor-live-container-statistics`)

1. Start the lab:
   ```bash
   tld start dkr-monitor-live-container-statistics
   ```
2. Capture a `docker stats --no-stream` snapshot for `obs-stats-app` into `$HOME/obs-labs/stats/live-stats.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect Container Health State (`dkr-inspect-container-health-state`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-health-state
   ```
2. Inspect `State.Health.Status` on `obs-health-demo` using `docker inspect` and write the status (`healthy`) to `$HOME/obs-labs/health-state/state.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Monitor Container Processes (`dkr-monitor-container-processes`)

1. Start the lab:
   ```bash
   tld start dkr-monitor-container-processes
   ```
2. Capture `docker top obs-proc-demo` output into `$HOME/obs-labs/proc-mon/top.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Collect Container Inspection Data (`dkr-collect-container-inspection-data`)

1. Start the lab:
   ```bash
   tld start dkr-collect-container-inspection-data
   ```
2. Collect structured JSON state (`docker inspect --format '{{json .State}}' obs-collect-demo`) into `$HOME/obs-labs/collect/state.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

