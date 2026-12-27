#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Monitors Container Processes
# Module: docker-monitoring-and-observability
# Section: 02-docker-native-monitoring
# Lab ID: dkr-monitor-container-processes
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-monitor-container-processes"

# Step 1: Run docker top obs-proc-demo and save output to top.txt (fallback to docker exec ps if DinD cgroup hides PIDs)
student_exec \
  --step-name "Capture docker top obs-proc-demo to top.txt" \
  --cmd "docker top obs-proc-demo > \$HOME/obs-labs/proc-mon/top.txt && { grep -q sleep \$HOME/obs-labs/proc-mon/top.txt || docker exec obs-proc-demo ps -eo pid,comm > \$HOME/obs-labs/proc-mon/top.txt; }" \
  --expect-exit-code 0

# Step 2: Verify top.txt contents
student_exec \
  --step-name "Verify top.txt contents" \
  --cmd "cat \$HOME/obs-labs/proc-mon/top.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sleep"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container processes monitored with docker top."

