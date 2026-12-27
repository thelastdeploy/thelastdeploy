#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Follows Live Container Logs
# Module: docker-container-inspection-and-logging
# Section: 04-container-logs-and-log-management
# Lab ID: dkr-follow-live-container-logs
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-follow-live-container-logs"

# Step 1: Verify insp-live-app is running
student_exec \
  --step-name "Check insp-live-app is running" \
  --cmd "docker ps --filter name=insp-live-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "insp-live-app"

# Step 2: Follow live logs briefly with timeout and save to live.log
student_exec \
  --step-name "Follow live logs with timeout 3" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && timeout 3 docker logs -f --tail 3 insp-live-app > \"\$HOME/insp-labs/live.log\" 2>&1 || true" \
  --expect-exit-code 0

# Step 3: Self-verify live.log contains tick-<n>
student_exec \
  --step-name "Verify live.log contains tick lines" \
  --cmd "cat \"\$HOME/insp-labs/live.log\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "tick-"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Live container logs followed and captured."

