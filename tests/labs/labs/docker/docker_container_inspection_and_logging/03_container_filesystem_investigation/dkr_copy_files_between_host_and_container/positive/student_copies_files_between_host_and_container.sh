#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Copies Files Between Host and Container
# Module: docker-container-inspection-and-logging
# Section: 03-container-filesystem-investigation
# Lab ID: dkr-copy-files-between-host-and-container
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-copy-files-between-host-and-container"

# Step 1: Inspect host_note.txt on host
student_exec \
  --step-name "Check $HOME/insp-labs/host_note.txt" \
  --cmd "cat \"\$HOME/insp-labs/host_note.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "host-note"

# Step 2: Copy files in both directions with docker cp
student_exec \
  --step-name "Copy /opt/report.txt from container to host" \
  --cmd "docker cp insp-cp-app:/opt/report.txt \"\$HOME/insp-labs/report.txt\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Copy host_note.txt from host to container" \
  --cmd "docker cp \"\$HOME/insp-labs/host_note.txt\" insp-cp-app:/opt/host_note.txt" \
  --expect-exit-code 0

# Step 3: Self-verify both copied files
student_exec \
  --step-name "Verify report.txt on host and host_note.txt in container" \
  --cmd "cat \"\$HOME/insp-labs/report.txt\" && docker exec insp-cp-app cat /opt/host_note.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "container-report"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bidirectional docker cp verified."

