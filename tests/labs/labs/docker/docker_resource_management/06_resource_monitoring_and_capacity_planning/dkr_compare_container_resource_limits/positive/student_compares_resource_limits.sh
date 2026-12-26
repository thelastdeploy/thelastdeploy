#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Container Resource Limits
# Module: docker-resource-management
# Section: 06-resource-monitoring-and-capacity-planning
# Lab ID: dkr-compare-container-resource-limits
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-container-resource-limits"

# Step 1: Inspect Memory and PidsLimit across res-lim-1 and res-lim-2
student_exec \
  --step-name "Inspect resource limits on res-lim-1 and res-lim-2" \
  --cmd "docker inspect --format '{{.Name}} mem={{.HostConfig.Memory}} pids={{.HostConfig.PidsLimit}}' res-lim-1 res-lim-2" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mem=0"

# Step 2: Record unbounded container name to unbounded.txt
student_exec \
  --step-name "Write res-lim-2 to unbounded.txt" \
  --cmd "echo 'res-lim-2' > \$HOME/res-labs/compare-lim/unbounded.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Unbounded container 'res-lim-2' identified."

