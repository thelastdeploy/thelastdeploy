#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Monitoring Stack Recovery
# Module: docker-monitoring-and-observability
# Section: 07-monitoring-operations-and-troubleshooting
# Lab ID: dkr-validate-monitoring-stack-recovery
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-monitoring-stack-recovery"

# Step 1: Start exporter service
student_exec \
  --step-name "Start stopped exporter service" \
  --cmd "cd \$HOME/obs-labs/stack-recover && docker compose start exporter" \
  --expect-exit-code 0

# Step 2: Wait for app_metrics up == 1 and save recovered.json
student_exec \
  --step-name "Poll /api/v1/query?query=up until app_metrics is 1" \
  --cmd "cd \$HOME/obs-labs/stack-recover && for i in \$(seq 1 15); do curl -fsS 'http://localhost:9097/api/v1/query?query=up' > recovered.json 2>/dev/null && jq -e '.data.result[] | select(.metric.job==\"app_metrics\" and .value[1]==\"1\")' recovered.json >/dev/null && break; sleep 1; done && cat recovered.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app_metrics"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Monitoring stack recovered and app_metrics reporting up == 1."

