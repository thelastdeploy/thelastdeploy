#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures GELF Logging Driver
# Module: docker-logging-drivers
# Section: 05-remote-logging-drivers
# Lab ID: dkr-configure-gelf-logging-driver
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-gelf-logging-driver"

# Step 1: Start log-gelf-app with --log-driver=gelf
student_exec \
  --step-name "Run log-gelf-app with gelf driver" \
  --cmd "docker run -d --name log-gelf-app --log-driver=gelf --log-opt gelf-address=udp://127.0.0.1:12201 alpine:3.18.5 sh -c 'echo gelf-test-msg; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Verify /tmp/gelf_rx.log is non-empty
student_exec \
  --step-name "Verify /tmp/gelf_rx.log received GELF payload" \
  --cmd "sleep 1 && test -s /tmp/gelf_rx.log" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container configured with GELF logging driver and packets received."

