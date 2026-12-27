#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Resource Alerts
# Module: docker-monitoring-and-observability
# Section: 05-monitoring-dashboards-and-alerting
# Lab ID: dkr-configure-container-resource-alerts
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-resource-alerts"

# Step 1: Define InstanceDown alert rule in rules.yml
student_exec \
  --step-name "Configure InstanceDown rule in rules.yml" \
  --cmd "cat <<'EOF' > \$HOME/obs-labs/alerts/rules.yml
groups:
  - name: container_alerts
    rules:
      - alert: InstanceDown
        expr: up == 0
EOF" \
  --expect-exit-code 0

# Step 2: Start Prometheus and verify /api/v1/rules lists InstanceDown
student_exec \
  --step-name "Start Prometheus and verify /api/v1/rules" \
  --cmd "cd \$HOME/obs-labs/alerts && docker compose up -d && for i in \$(seq 1 15); do curl -fsS http://localhost:9093/api/v1/rules 2>/dev/null | grep -q 'InstanceDown' && break; sleep 1; done && curl -fsS http://localhost:9093/api/v1/rules" \
  --expect-exit-code 0 \
  --expect-stdout-contains "InstanceDown"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Prometheus alerting rule 'InstanceDown' loaded."

