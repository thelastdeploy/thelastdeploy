# Monitoring Operations and Troubleshooting

When dashboards go blank, the monitoring pipeline itself must be debugged systematically:

1. **Verify target container is running and exposing `/metrics`:** Test directly from the Compose network or host (`curl`).
2. **Inspect Prometheus `/api/v1/targets`:** Look at `health` (`"up"` vs `"down"`) and `lastError` (`connection refused`, `no such host`, `HTTP 404`) to distinguish DNS/network mismatches from wrong ports or paths.
3. **Validate recovery:** Confirm `health` returns to `"up"` and PromQL `up == 1` after fixing the configuration.

---

## Lab Tasks

### Task 1: Diagnose Missing Container Metrics (`dkr-diagnose-missing-container-metrics`)

1. Start the lab:
   ```bash
   tld start dkr-diagnose-missing-container-metrics
   ```
2. Diagnose why Prometheus (`http://localhost:9095/api/v1/targets`) cannot scrape `exporter` (wrong port in `prometheus.yml`), fix `prometheus.yml`, recreate Prometheus, and verify the target becomes `up`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Investigate Monitoring Target Failures (`dkr-investigate-monitoring-target-failures`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-monitoring-target-failures
   ```
2. Query `http://localhost:9096/api/v1/targets` to inspect the failing target's `lastError`, save `/api/v1/targets` JSON to `$HOME/obs-labs/target-fail/targets.json`, and record the failing job name in `failing-job.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Validate Monitoring Stack Recovery (`dkr-validate-monitoring-stack-recovery`)

1. Start the lab:
   ```bash
   tld start dkr-validate-monitoring-stack-recovery
   ```
2. Bring the stopped `exporter` service back up in `$HOME/obs-labs/stack-recover`, wait for Prometheus (`http://localhost:9097`) to report `up == 1` for `app_metrics`, and save `/api/v1/query?query=up` to `recovered.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

