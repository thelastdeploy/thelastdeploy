#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Exposes Container Metrics Endpoint
# Module: docker-monitoring-and-observability
# Section: 04-metrics-and-monitoring-exporters
# Lab ID: dkr-expose-container-metrics-endpoint
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-expose-container-metrics-endpoint"

# Step 1: Start obs-metrics-app serving /metrics on port 8120
student_exec \
  --step-name "Run obs-metrics-app nginx container" \
  --cmd "docker run -d --name obs-metrics-app -p 8120:80 -v \$HOME/obs-labs/exporter/html:/usr/share/nginx/html:ro nginx:alpine" \
  --expect-exit-code 0

# Step 2: Verify http://localhost:8120/metrics returns app_requests_total 42
student_exec \
  --step-name "Verify /metrics exposition output" \
  --cmd "sleep 2 && curl -fsS http://localhost:8120/metrics" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app_requests_total 42"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container /metrics endpoint exposed and verified."

