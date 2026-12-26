#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Examines Container Process Signals
# Module: docker-runtime-internals
# Section: 04-container-process-and-execution-model
# Lab ID: dkr-examine-container-process-signals
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-examine-container-process-signals"

# Step 1: Start rti-sig-trap with SIGTERM trap and stop it gracefully
student_exec \
  --step-name "Run rti-sig-trap with TERM trap and stop it" \
  --cmd "docker run -d --name rti-sig-trap alpine:3.18.5 sh -c 'trap \"echo CAUGHT_TERM; exit 0\" TERM; while true; do sleep 1; done' && sleep 1 && docker stop rti-sig-trap" \
  --expect-exit-code 0

# Step 2: Verify CAUGHT_TERM in docker logs
student_exec \
  --step-name "Verify CAUGHT_TERM in docker logs" \
  --cmd "docker logs rti-sig-trap" \
  --expect-exit-code 0 \
  --expect-stdout-contains "CAUGHT_TERM"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Graceful SIGTERM handling by PID 1 verified."
