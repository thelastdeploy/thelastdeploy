#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Identifies Container CPU Bottlenecks
# Module: docker-monitoring-and-observability
# Section: 06-container-performance-diagnostics
# Lab ID: dkr-identify-container-cpu-bottlenecks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-identify-container-cpu-bottlenecks"

# Step 1: Inspect CPU usage across obs-cpu-idle and obs-cpu-busy
student_exec \
  --step-name "Check docker stats for obs-cpu-idle and obs-cpu-busy" \
  --cmd "docker stats --no-stream obs-cpu-idle obs-cpu-busy" \
  --expect-exit-code 0 \
  --expect-stdout-contains "obs-cpu-busy"

# Step 2: Record CPU-bound container name in hot-container.txt
student_exec \
  --step-name "Write obs-cpu-busy to hot-container.txt" \
  --cmd "echo 'obs-cpu-busy' > \$HOME/obs-labs/cpu-diag/hot-container.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: CPU bottleneck container identified."

