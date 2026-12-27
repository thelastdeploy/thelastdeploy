#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Monitors Live Container Statistics
# Module: docker-monitoring-and-observability
# Section: 02-docker-native-monitoring
# Lab ID: dkr-monitor-live-container-statistics
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-monitor-live-container-statistics"

# Step 1: Capture docker stats --no-stream for obs-stats-app
student_exec \
  --step-name "Capture docker stats snapshot to live-stats.txt" \
  --cmd "docker stats --no-stream obs-stats-app > \$HOME/obs-labs/stats/live-stats.txt" \
  --expect-exit-code 0

# Step 2: Verify live-stats.txt contents
student_exec \
  --step-name "Verify live-stats.txt contents" \
  --cmd "cat \$HOME/obs-labs/stats/live-stats.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "obs-stats-app"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Live container statistics captured."

