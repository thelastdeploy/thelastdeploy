#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Resource Usage
# Module: docker-container-inspection-and-logging
# Section: 02-investigating-container-processes
# Lab ID: dkr-investigate-container-resource-usage
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-resource-usage"

# Step 1: Capture docker stats snapshot
student_exec \
  --step-name "Run docker stats --no-stream on insp-stats-app" \
  --cmd "docker stats --no-stream insp-stats-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "insp-stats-app"

# Step 2: Save formatted snapshot to stats.txt
student_exec \
  --step-name "Save formatted stats to stats.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker stats --no-stream --format '{{.Name}}|{{.MemUsage}}' insp-stats-app > \"\$HOME/insp-labs/stats.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify stats.txt
student_exec \
  --step-name "Verify stats.txt contents" \
  --cmd "cat \"\$HOME/insp-labs/stats.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "insp-stats-app|"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container resource usage snapshot recorded."

