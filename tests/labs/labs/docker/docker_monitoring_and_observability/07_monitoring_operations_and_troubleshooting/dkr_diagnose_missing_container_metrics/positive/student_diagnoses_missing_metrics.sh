#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Missing Container Metrics
# Module: docker-monitoring-and-observability
# Section: 07-monitoring-operations-and-troubleshooting
# Lab ID: dkr-diagnose-missing-container-metrics
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-missing-container-metrics"

# Step 1: Fix prometheus.yml to scrape exporter:80 instead of exporter:9999
student_exec \
  --step-name "Fix exporter scrape target port in prometheus.yml" \
  --cmd "cat <<'EOF' > \$HOME/obs-labs/missing-metrics/prometheus.yml
global:
  scrape_interval: 2s
scrape_configs:
  - job_name: exporter
    fallback_scrape_protocol: PrometheusText0.0.4
    static_configs:
      - targets: [\"exporter:80\"]
EOF" \
  --expect-exit-code 0

# Step 2: Recreate prometheus and wait for exporter target to report up
student_exec \
  --step-name "Recreate Prometheus and verify exporter target is up" \
  --cmd "cd \$HOME/obs-labs/missing-metrics && docker compose up -d --force-recreate prometheus && for i in \$(seq 1 15); do curl -fsS http://localhost:9095/api/v1/targets 2>/dev/null | jq -e '.data.activeTargets[] | select(.labels.job==\"exporter\" and .health==\"up\")' >/dev/null && break; sleep 1; done && curl -fsS http://localhost:9095/api/v1/targets" \
  --expect-exit-code 0 \
  --expect-stdout-contains "\"health\":\"up\""

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Missing container metrics diagnosed and Prometheus target is up."

