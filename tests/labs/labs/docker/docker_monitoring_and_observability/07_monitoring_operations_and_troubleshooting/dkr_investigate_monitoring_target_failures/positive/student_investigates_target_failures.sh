#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Monitoring Target Failures
# Module: docker-monitoring-and-observability
# Section: 07-monitoring-operations-and-troubleshooting
# Lab ID: dkr-investigate-monitoring-target-failures
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-monitoring-target-failures"

# Step 1: Query /api/v1/targets and save targets.json
student_exec \
  --step-name "Save /api/v1/targets JSON to targets.json" \
  --cmd "for i in \$(seq 1 15); do curl -fsS http://localhost:9096/api/v1/targets > \$HOME/obs-labs/target-fail/targets.json && jq -e '.data.activeTargets[] | select(.labels.job==\"broken_service\" and .health==\"down\")' \$HOME/obs-labs/target-fail/targets.json >/dev/null 2>&1 && break; sleep 1; done" \
  --expect-exit-code 0

# Step 2: Identify failing job and record in failing-job.txt
student_exec \
  --step-name "Extract failing job name to failing-job.txt" \
  --cmd "jq -r '.data.activeTargets[] | select(.health==\"down\") | .labels.job' \$HOME/obs-labs/target-fail/targets.json | head -n1 > \$HOME/obs-labs/target-fail/failing-job.txt && cat \$HOME/obs-labs/target-fail/failing-job.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "broken_service"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Failing Prometheus scrape target identified."

