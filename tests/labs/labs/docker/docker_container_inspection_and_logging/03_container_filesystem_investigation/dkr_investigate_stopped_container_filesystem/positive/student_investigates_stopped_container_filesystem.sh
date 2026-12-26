#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Stopped Container Filesystem
# Module: docker-container-inspection-and-logging
# Section: 03-container-filesystem-investigation
# Lab ID: dkr-investigate-stopped-container-filesystem
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-stopped-container-filesystem"

# Step 1: Verify insp-stopped-fs is exited
student_exec \
  --step-name "Confirm insp-stopped-fs is exited" \
  --cmd "docker ps -a --filter name=insp-stopped-fs" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Exited"

# Step 2: Copy /var/log/crash.log from exited container without starting it
student_exec \
  --step-name "Extract /var/log/crash.log via docker cp" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && docker cp insp-stopped-fs:/var/log/crash.log \"\$HOME/insp-labs/crash.log\"" \
  --expect-exit-code 0

# Step 3: Self-verify crash.log contents
student_exec \
  --step-name "Verify crash.log contents" \
  --cmd "cat \"\$HOME/insp-labs/crash.log\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "crash-clue-42"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Extracted file from stopped container filesystem."

