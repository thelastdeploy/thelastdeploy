#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Processes
# Module: docker-container-inspection-and-logging
# Section: 02-investigating-container-processes
# Lab ID: dkr-inspect-container-processes
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-processes"

# Step 1: Inspect running processes with docker top (fallback to docker exec ps if DinD cgroup hides PIDs)
student_exec \
  --step-name "Run docker top on insp-proc-app" \
  --cmd "OUT=\$(docker top insp-proc-app -eo pid,comm); if echo \"\$OUT\" | grep -q sleep; then echo \"\$OUT\"; else docker exec insp-proc-app ps -eo pid,comm; fi" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sleep"

# Step 2: Save process list to top_procs.txt
student_exec \
  --step-name "Save docker top output to top_procs.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker top insp-proc-app -eo pid,comm > \"\$HOME/insp-labs/top_procs.txt\" && { grep -q sleep \"\$HOME/insp-labs/top_procs.txt\" || docker exec insp-proc-app ps -eo pid,comm > \"\$HOME/insp-labs/top_procs.txt\"; }" \
  --expect-exit-code 0

# Step 3: Self-verify top_procs.txt
student_exec \
  --step-name "Verify top_procs.txt contains both sleep processes" \
  --cmd "grep -c 'sleep' \"\$HOME/insp-labs/top_procs.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "2"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container processes inspected via docker top."

