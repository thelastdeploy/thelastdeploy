#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Deploys Grafana Monitoring Stack
# Module: docker-monitoring-and-observability
# Section: 05-monitoring-dashboards-and-alerting
# Lab ID: dkr-deploy-grafana-monitoring-stack
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-deploy-grafana-monitoring-stack"

# Step 1: Add grafana service to compose.yaml
student_exec \
  --step-name "Add grafana service to compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/obs-labs/grafana-stack/compose.yaml
services:
  prometheus:
    image: prom/prometheus:latest
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
    ports:
      - \"9092:9090\"
  grafana:
    image: grafana/grafana:latest
    ports:
      - \"3000:3000\"
    volumes:
      - ./provisioning:/etc/grafana/provisioning:ro
EOF" \
  --expect-exit-code 0

# Step 2: Start stack and wait for Grafana /api/health
student_exec \
  --step-name "Start stack and verify Grafana /api/health" \
  --cmd "cd \$HOME/obs-labs/grafana-stack && docker compose up -d && for i in \$(seq 1 20); do curl -fsS http://localhost:3000/api/health 2>/dev/null | grep -q 'ok' && break; sleep 1; done && curl -fsS http://localhost:3000/api/health" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ok"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Local Prometheus + Grafana monitoring stack deployed."

