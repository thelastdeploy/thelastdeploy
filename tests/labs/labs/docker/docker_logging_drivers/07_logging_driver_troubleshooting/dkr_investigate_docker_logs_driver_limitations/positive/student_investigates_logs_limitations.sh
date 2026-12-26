#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Docker Logs Driver Limitations
# Module: docker-logging-drivers
# Section: 07-logging-driver-troubleshooting
# Lab ID: dkr-investigate-docker-logs-driver-limitations
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-docker-logs-driver-limitations"

# Step 1: Confirm docker logs fails on log-lim-none and log-lim-nocache
student_exec \
  --step-name "Verify docker logs is unavailable for none and cache-disabled" \
  --cmd "! docker logs log-lim-none >/dev/null 2>&1 && ! docker logs log-lim-nocache >/dev/null 2>&1" \
  --expect-exit-code 0

# Step 2: Record findings in limitations.txt
student_exec \
  --step-name "Write limitations.txt" \
  --cmd "printf 'log-lim-none=unavailable\nlog-lim-nocache=unavailable\n' > \$HOME/log-labs/lim/limitations.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: docker logs driver limitations investigated and recorded."

