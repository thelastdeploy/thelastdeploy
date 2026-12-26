#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Unhealthy Container State
# Module: docker-monitoring-and-observability
# Section: 03-container-health-and-readiness
# Lab ID: dkr-investigate-unhealthy-container-state
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-unhealthy-container-state"

# Step 1: Capture failing healthcheck probe output into failing-output.txt
student_exec \
  --step-name "Save failing probe output from State.Health.Log" \
  --cmd "docker inspect --format '{{json .State.Health.Log}}' obs-hc-unhealthy | jq -r '.[-1].Output' > \$HOME/obs-labs/hc-unhealthy/failing-output.txt" \
  --expect-exit-code 0

# Step 2: Create /tmp/ready inside obs-hc-unhealthy and wait for recovery
student_exec \
  --step-name "Create /tmp/ready and wait for healthy status" \
  --cmd "docker exec obs-hc-unhealthy touch /tmp/ready && for i in \$(seq 1 15); do [ \"\$(docker inspect --format '{{.State.Health.Status}}' obs-hc-unhealthy)\" = 'healthy' ] && break; sleep 1; done && docker inspect --format '{{.State.Health.Status}}' obs-hc-unhealthy" \
  --expect-exit-code 0 \
  --expect-stdout-contains "healthy"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Unhealthy container diagnosed and recovered to healthy."

