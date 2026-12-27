#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Healthcheck Timing
# Module: docker-monitoring-and-observability
# Section: 03-container-health-and-readiness
# Lab ID: dkr-configure-healthcheck-timing
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-healthcheck-timing"

# Step 1: Start obs-hc-timed with interval, timeout, retries, and start-period
student_exec \
  --step-name "Run obs-hc-timed with custom healthcheck timing" \
  --cmd "docker run -d --name obs-hc-timed --health-cmd='true' --health-interval=5s --health-timeout=2s --health-retries=3 --health-start-period=10s alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect Config.Healthcheck
student_exec \
  --step-name "Verify Config.Healthcheck timing fields" \
  --cmd "docker inspect --format '{{json .Config.Healthcheck}}' obs-hc-timed" \
  --expect-exit-code 0 \
  --expect-stdout-contains "10000000000"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Healthcheck interval, timeout, retries, and start-period configured."

