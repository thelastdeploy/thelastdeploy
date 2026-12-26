#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Remote Logging Drivers
# Module: docker-logging-drivers
# Section: 05-remote-logging-drivers
# Lab ID: dkr-compare-remote-logging-drivers
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-remote-logging-drivers"

# Step 1: Inspect LogConfig.Type across log-rem-syslog, log-rem-fluentd, and log-rem-gelf
student_exec \
  --step-name "Record remote logging drivers to remote-summary.txt" \
  --cmd "docker inspect --format '{{.Name}}={{.HostConfig.LogConfig.Type}}' log-rem-syslog log-rem-fluentd log-rem-gelf | sed 's|^/||' > \$HOME/log-labs/cmp-remote/remote-summary.txt" \
  --expect-exit-code 0

# Step 2: Verify remote-summary.txt contents
student_exec \
  --step-name "Verify remote-summary.txt contents" \
  --cmd "cat \$HOME/log-labs/cmp-remote/remote-summary.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "log-rem-gelf=gelf"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Remote logging drivers inspected and compared."

