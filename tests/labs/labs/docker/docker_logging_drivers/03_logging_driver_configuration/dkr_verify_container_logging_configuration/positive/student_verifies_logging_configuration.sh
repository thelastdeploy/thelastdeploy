#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Container Logging Configuration
# Module: docker-logging-drivers
# Section: 03-logging-driver-configuration
# Lab ID: dkr-verify-container-logging-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-container-logging-configuration"

# Step 1: Inspect HostConfig.LogConfig JSON on log-verify-ctr and save to logconfig.json
student_exec \
  --step-name "Export HostConfig.LogConfig JSON to logconfig.json" \
  --cmd "docker inspect --format '{{json .HostConfig.LogConfig}}' log-verify-ctr > \$HOME/log-labs/verify-cfg/logconfig.json" \
  --expect-exit-code 0

# Step 2: Verify logconfig.json contents
student_exec \
  --step-name "Verify logconfig.json contents" \
  --cmd "cat \$HOME/log-labs/verify-cfg/logconfig.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "json-file"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container LogConfig JSON verified and saved."

