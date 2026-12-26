#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Monitors Container Resource Usage
# Module: docker-resource-management
# Section: 06-resource-monitoring-and-capacity-planning
# Lab ID: dkr-monitor-container-resource-usage
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-monitor-container-resource-usage"

# Step 1: Capture docker stats snapshot for res-mon-a and res-mon-b
student_exec \
  --step-name "Capture multi-container docker stats to stats-summary.txt" \
  --cmd "docker stats --no-stream --format '{{.Name}} {{.CPUPerc}} {{.MemUsage}} {{.PIDs}}' res-mon-a res-mon-b > \$HOME/res-labs/monitor/stats-summary.txt" \
  --expect-exit-code 0

# Step 2: Verify stats-summary.txt contents
student_exec \
  --step-name "Verify stats-summary.txt contents" \
  --cmd "cat \$HOME/res-labs/monitor/stats-summary.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "res-mon-b"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-container resource usage monitored and recorded."

