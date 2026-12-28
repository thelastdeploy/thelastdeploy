# Container Performance Diagnostics

When a service slows down or flaps between `healthy` and `unhealthy`, combining `docker stats`, `docker top`, and `State.Health.Log` reveals whether the root cause is CPU saturation, memory pressure, or an unresponsive application.

---

## Diagnostic Workflow

1. **Identify CPU bottlenecks:** Compare `CPUPerc` in `docker stats --no-stream` across containers and inspect hot processes with `docker top`.
2. **Track memory trends:** Watch `MemUsage` / `MemPerc` over multiple samples to distinguish normal cache warm-up from steady memory growth.
3. **Correlate metrics with health:** Check `State.Health.Log` timestamps alongside resource spikes to see if timeouts (`ExitCode: -1` or `1`) align with CPU throttling or memory exhaustion.

---

## Lab Tasks

### Task 1: Identify Container CPU Bottlenecks (`dkr-identify-container-cpu-bottlenecks`)

1. Start the lab:
   ```bash
   tld start dkr-identify-container-cpu-bottlenecks
   ```
2. Inspect `obs-cpu-idle` vs. `obs-cpu-busy` using `docker stats --no-stream` and record the name of the CPU-bound container in `$HOME/obs-labs/cpu-diag/hot-container.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Investigate Container Memory Trends (`dkr-investigate-container-memory-trends`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-container-memory-trends
   ```
2. Sample `MemUsage` on `obs-mem-trend` before and after allocating a bounded 8 MB tmpfs file inside `/dev/shm`, recording both snapshots in `$HOME/obs-labs/mem-trend/samples.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Correlate Container Metrics with Health (`dkr-correlate-container-metrics-with-health`)

1. Start the lab:
   ```bash
   tld start dkr-correlate-container-metrics-with-health
   ```
2. Inspect `obs-corr-app`'s `State.Health.Status` and `docker stats --no-stream`, then record both in `$HOME/obs-labs/correlate/correlation.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

