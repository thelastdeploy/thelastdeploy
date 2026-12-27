#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Queries Container Metrics
# Module: docker-monitoring-and-observability
# Section: 04-metrics-and-monitoring-exporters
# Lab ID: dkr-query-container-metrics
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-query-container-metrics"

# Step 1: Query PromQL up metric and save to up.json
student_exec \
  --step-name "Query Prometheus API for up metric" \
  --cmd "for i in \$(seq 1 15); do curl -fsS 'http://localhost:9091/api/v1/query?query=up' > \$HOME/obs-labs/prom-query/up.json && jq -e '.data.result | length >= 1' \$HOME/obs-labs/prom-query/up.json >/dev/null 2>&1 && break; sleep 1; done" \
  --expect-exit-code 0

# Step 2: Verify up.json status is success
student_exec \
  --step-name "Verify up.json status is success" \
  --cmd "jq -r '.status' \$HOME/obs-labs/prom-query/up.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "success"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Prometheus PromQL query executed and saved."

