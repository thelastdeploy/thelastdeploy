#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Health State
# Module: docker-monitoring-and-observability
# Section: 02-docker-native-monitoring
# Lab ID: dkr-inspect-container-health-state
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-health-state"

# Step 1: Wait until obs-health-demo is healthy and record State.Health.Status
student_exec \
  --step-name "Inspect State.Health.Status on obs-health-demo" \
  --cmd "for i in \$(seq 1 10); do [ \"\$(docker inspect --format '{{.State.Health.Status}}' obs-health-demo)\" = 'healthy' ] && break; sleep 1; done
docker inspect --format '{{.State.Health.Status}}' obs-health-demo > \$HOME/obs-labs/health-state/state.txt" \
  --expect-exit-code 0

# Step 2: Verify state.txt contains healthy
student_exec \
  --step-name "Verify state.txt contents" \
  --cmd "cat \$HOME/obs-labs/health-state/state.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "healthy"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container health state inspected."

