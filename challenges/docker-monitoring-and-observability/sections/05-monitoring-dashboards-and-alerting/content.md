# Monitoring Dashboards and Alerting

Metrics become actionable when paired with **dashboards** (for visual trend analysis) and **alert rules** (for automated incident detection).

---

## Provisioning Grafana + Prometheus with Compose

Grafana supports declarative datasource provisioning via `/etc/grafana/provisioning/datasources/*.yaml`, allowing a Compose monitoring stack to start with Prometheus already wired up:

```yaml
apiVersion: 1
datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: true
```

---

## Prometheus Alerting Rules

Prometheus evaluates PromQL alert expressions periodically (`evaluation_interval`) and exposes active/firing alerts at `/api/v1/alerts`:

```yaml
groups:
  - name: container_alerts
    rules:
      - alert: TargetDown
        expr: up == 0
        for: 5s
        labels:
          severity: critical
```

---

## Lab Tasks

### Task 1: Deploy Grafana Monitoring Stack (`dkr-deploy-grafana-monitoring-stack`)

1. Start the lab:
   ```bash
   tld start dkr-deploy-grafana-monitoring-stack
   ```
2. Complete `$HOME/obs-labs/grafana-stack/compose.yaml` to deploy `prometheus` and `grafana` (`3000:3000`) with the provisioned Prometheus datasource and verify Grafana's `/api/health` endpoint.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Build Container Resource Dashboard (`dkr-build-container-resource-dashboard`)

1. Start the lab:
   ```bash
   tld start dkr-build-container-resource-dashboard
   ```
2. Create a provisioned Grafana dashboard JSON `$HOME/obs-labs/dashboard/dashboards/container-overview.json` with panels querying `up` and `process_resident_memory_bytes`, and verify Grafana loads it via `/api/search`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure Container Resource Alerts (`dkr-configure-container-resource-alerts`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-resource-alerts
   ```
2. Add an alert rule file `$HOME/obs-labs/alerts/rules.yml` in Prometheus (`rule_files: ["rules.yml"]`) defining `InstanceDown` (`expr: up == 0`), restart/reload Prometheus, and verify `/api/v1/rules` lists `InstanceDown`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Test Monitoring Alert Delivery (`dkr-test-monitoring-alert-delivery`)

1. Start the lab:
   ```bash
   tld start dkr-test-monitoring-alert-delivery
   ```
2. Stop the scraped `target-app` container so Prometheus evaluates `up == 0`, then query `http://localhost:9094/api/v1/alerts` and save the JSON response showing the firing `TargetDown` alert to `$HOME/obs-labs/alert-test/alerts.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

