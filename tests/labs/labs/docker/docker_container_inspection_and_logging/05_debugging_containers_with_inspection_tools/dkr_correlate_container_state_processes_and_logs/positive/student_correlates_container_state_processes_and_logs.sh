#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Correlates Container State, Processes, and Logs
# Module: docker-container-inspection-and-logging
# Section: 05-debugging-containers-with-inspection-tools
# Lab ID: dkr-correlate-container-state-processes-and-logs
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-correlate-container-state-processes-and-logs"

# Step 1: Inspect container state
student_exec \
  --step-name "Inspect container state for insp-corr-app" \
  --cmd "docker inspect insp-corr-app --format '{{.State.Status}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "running"

# Step 2: Check running processes inside the container
student_exec \
  --step-name "Inspect running processes with docker top" \
  --cmd "OUT=\$(docker top insp-corr-app); if echo \"\$OUT\" | grep -q sleep; then echo \"\$OUT\"; else docker exec insp-corr-app ps -eo pid,comm; fi" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sleep"

# Step 3: Check readiness log output
student_exec \
  --step-name "Inspect container logs for readiness line" \
  --cmd "docker logs insp-corr-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "service-ready:port=9000"

# Step 4: Write correlated findings to correlation.txt
student_exec \
  --step-name "Record correlated findings in \$HOME/insp-labs/correlation.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && printf 'status=%s\nprocess=sleep\nlog=%s\n' \"\$(docker inspect insp-corr-app --format '{{.State.Status}}')\" \"\$(docker logs insp-corr-app | head -n1)\" > \"\$HOME/insp-labs/correlation.txt\"" \
  --expect-exit-code 0

# Step 5: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container state, processes, and logs correlated."

