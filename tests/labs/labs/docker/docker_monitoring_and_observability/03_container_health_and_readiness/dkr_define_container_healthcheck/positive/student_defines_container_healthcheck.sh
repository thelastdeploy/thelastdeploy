#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Defines Container Healthcheck
# Module: docker-monitoring-and-observability
# Section: 03-container-health-and-readiness
# Lab ID: dkr-define-container-healthcheck
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-define-container-healthcheck"

# Step 1: Start obs-hc-web with HTTP healthcheck
student_exec \
  --step-name "Run obs-hc-web with HTTP healthcheck" \
  --cmd "docker run -d --name obs-hc-web --health-cmd=\"wget -qO- http://localhost:80/ >/dev/null || exit 1\" --health-interval=2s --health-retries=3 nginx:alpine" \
  --expect-exit-code 0

# Step 2: Wait for obs-hc-web to become healthy
student_exec \
  --step-name "Wait until obs-hc-web reports healthy" \
  --cmd "for i in \$(seq 1 15); do [ \"\$(docker inspect --format '{{.State.Health.Status}}' obs-hc-web)\" = 'healthy' ] && break; sleep 1; done && docker inspect --format '{{.State.Health.Status}}' obs-hc-web" \
  --expect-exit-code 0 \
  --expect-stdout-contains "healthy"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'obs-hc-web' healthcheck is healthy."

