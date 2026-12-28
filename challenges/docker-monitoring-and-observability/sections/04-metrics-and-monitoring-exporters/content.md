# Metrics and Monitoring Exporters

To track trends over time rather than only live terminal snapshots, containers expose time-series **metrics** that a collector such as **Prometheus** scrapes periodically over HTTP.

---

## Prometheus + Exporters Architecture

1. **Application `/metrics` endpoint:** Exposes plain-text Prometheus exposition format (`# TYPE ... counter`, `http_requests_total 42`).
2. **cAdvisor:** Inspects host cgroups and Docker containers to export per-container CPU, memory, network, and filesystem metrics at `/metrics`.
3. **Prometheus:** Periodically scrapes configured targets (`scrape_configs:`), stores time-series data, and exposes a PromQL query API at `/api/v1/query`.

---

## Lab Tasks

### Task 1: Run Prometheus Monitoring Container (`dkr-run-prometheus-monitoring-container`)

1. Start the lab:
   ```bash
   tld start dkr-run-prometheus-monitoring-container
   ```
2. Launch a local `prom/prometheus:latest` container named `obs-prom` with `$HOME/obs-labs/prom/prometheus.yml` mounted at `/etc/prometheus/prometheus.yml` and port `9090:9090` published, and verify `http://localhost:9090/-/ready`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Expose Container Metrics Endpoint (`dkr-expose-container-metrics-endpoint`)

1. Start the lab:
   ```bash
   tld start dkr-expose-container-metrics-endpoint
   ```
2. Run `obs-metrics-app` (`nginx:alpine`) serving the Prometheus-format `/metrics` file on port `8120:80` and verify `http://localhost:8120/metrics` returns `app_requests_total`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure cAdvisor Monitoring (`dkr-configure-cadvisor-monitoring`)

1. Start the lab:
   ```bash
   tld start dkr-configure-cadvisor-monitoring
   ```
2. Launch a local `gcr.io/cadvisor/cadvisor:latest` container named `obs-cadvisor` on port `8121:8080` and verify `http://localhost:8121/metrics` returns `container_cpu_usage_seconds_total` (or `cadvisor_version_info`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Query Container Metrics (`dkr-query-container-metrics`)

1. Start the lab:
   ```bash
   tld start dkr-query-container-metrics
   ```
2. Query Prometheus at `http://localhost:9091/api/v1/query?query=up` and save the JSON response to `$HOME/obs-labs/prom-query/up.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

