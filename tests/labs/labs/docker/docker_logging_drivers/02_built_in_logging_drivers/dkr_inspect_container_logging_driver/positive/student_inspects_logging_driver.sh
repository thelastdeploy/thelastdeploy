#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Logging Driver
# Module: docker-logging-drivers
# Section: 02-built-in-logging-drivers
# Lab ID: dkr-inspect-container-logging-driver
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-logging-driver"

# Step 1: Inspect daemon and container logging drivers and save to driver-info.txt
student_exec \
  --step-name "Save daemon and container logging drivers to driver-info.txt" \
  --cmd "printf 'daemon=%s\ncontainer=%s\n' \"\$(docker info --format '{{.LoggingDriver}}')\" \"\$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-inspect-demo)\" > \$HOME/log-labs/inspect-drv/driver-info.txt" \
  --expect-exit-code 0

# Step 2: Verify driver-info.txt contents
student_exec \
  --step-name "Verify driver-info.txt contents" \
  --cmd "cat \$HOME/log-labs/inspect-drv/driver-info.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "container="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Daemon and container logging drivers inspected."

