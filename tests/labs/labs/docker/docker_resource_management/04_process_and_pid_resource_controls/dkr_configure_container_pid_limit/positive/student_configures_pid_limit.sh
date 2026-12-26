#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container PID Limit
# Module: docker-resource-management
# Section: 04-process-and-pid-resource-controls
# Lab ID: dkr-configure-container-pid-limit
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-pid-limit"

# Step 1: Start res-pid-limit with --pids-limit=32
student_exec \
  --step-name "Run res-pid-limit with --pids-limit=32" \
  --cmd "docker run -d --name res-pid-limit --pids-limit=32 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify HostConfig.PidsLimit is 32
student_exec \
  --step-name "Verify PidsLimit is 32" \
  --cmd "docker inspect --format '{{.HostConfig.PidsLimit}}' res-pid-limit" \
  --expect-exit-code 0 \
  --expect-stdout-contains "32"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'res-pid-limit' configured with --pids-limit=32."

