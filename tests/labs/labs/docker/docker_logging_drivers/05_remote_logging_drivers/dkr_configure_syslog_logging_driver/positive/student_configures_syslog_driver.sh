#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Syslog Logging Driver
# Module: docker-logging-drivers
# Section: 05-remote-logging-drivers
# Lab ID: dkr-configure-syslog-logging-driver
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-syslog-logging-driver"

# Step 1: Start log-syslog-app with --log-driver=syslog
student_exec \
  --step-name "Run log-syslog-app with syslog driver" \
  --cmd "docker run -d --name log-syslog-app --log-driver=syslog --log-opt syslog-address=udp://127.0.0.1:5514 alpine:3.18.5 sh -c 'echo syslog-test-msg; sleep infinity'" \
  --expect-exit-code 0

# Step 2: Verify syslog_rx.log received the message
student_exec \
  --step-name "Verify /tmp/syslog_rx.log received syslog-test-msg" \
  --cmd "sleep 1 && grep -q 'syslog-test-msg' /tmp/syslog_rx.log" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container logs forwarded via syslog driver to local receiver."

