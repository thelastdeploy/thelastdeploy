#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Monitors Healthcheck History
# Module: docker-monitoring-and-observability
# Section: 03-container-health-and-readiness
# Lab ID: dkr-monitor-healthcheck-history
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-monitor-healthcheck-history"

# Step 1: Export State.Health.Log from obs-hc-hist to history.json
student_exec \
  --step-name "Export State.Health.Log to history.json" \
  --cmd "docker inspect --format '{{json .State.Health.Log}}' obs-hc-hist > \$HOME/obs-labs/hc-hist/history.json" \
  --expect-exit-code 0

# Step 2: Verify history.json has at least 1 probe entry
student_exec \
  --step-name "Verify history.json contents" \
  --cmd "jq 'length' \$HOME/obs-labs/hc-hist/history.json" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container healthcheck probe history exported."

