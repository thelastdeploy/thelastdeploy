#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Prometheus Monitoring Container
# Module: docker-monitoring-and-observability
# Section: 04-metrics-and-monitoring-exporters
# Lab ID: dkr-run-prometheus-monitoring-container
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-prometheus-monitoring-container"

# Step 1: Start obs-prom with mounted prometheus.yml
student_exec \
  --step-name "Run obs-prom Prometheus container" \
  --cmd "docker run -d --name obs-prom -p 9090:9090 -v \$HOME/obs-labs/prom/prometheus.yml:/etc/prometheus/prometheus.yml:ro prom/prometheus:latest" \
  --expect-exit-code 0

# Step 2: Wait for Prometheus readiness endpoint
student_exec \
  --step-name "Verify Prometheus /-/ready endpoint" \
  --cmd "for i in \$(seq 1 15); do curl -fsS http://localhost:9090/-/ready >/dev/null 2>&1 && break; sleep 1; done && curl -fsS http://localhost:9090/-/ready" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Ready"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Local Prometheus container running and ready."

