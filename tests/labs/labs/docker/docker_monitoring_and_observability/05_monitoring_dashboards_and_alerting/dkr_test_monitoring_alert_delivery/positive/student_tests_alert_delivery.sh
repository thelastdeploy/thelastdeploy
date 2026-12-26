#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tests Monitoring Alert Delivery
# Module: docker-monitoring-and-observability
# Section: 05-monitoring-dashboards-and-alerting
# Lab ID: dkr-test-monitoring-alert-delivery
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-test-monitoring-alert-delivery"

# Step 1: Stop target-app to trigger TargetDown alert
student_exec \
  --step-name "Stop target-app to trigger TargetDown" \
  --cmd "cd \$HOME/obs-labs/alert-test && docker compose stop target-app" \
  --expect-exit-code 0

# Step 2: Wait for Prometheus to evaluate alert and save /api/v1/alerts to alerts.json
student_exec \
  --step-name "Poll /api/v1/alerts until TargetDown appears" \
  --cmd "cd \$HOME/obs-labs/alert-test && for i in \$(seq 1 15); do curl -fsS http://localhost:9094/api/v1/alerts > alerts.json 2>/dev/null && grep -q 'TargetDown' alerts.json && break; sleep 1; done && cat alerts.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "TargetDown"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Monitoring alert evaluation tested and captured."

