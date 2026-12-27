#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Log Storage
# Module: docker-logging-drivers
# Section: 04-log-rotation-and-retention
# Lab ID: dkr-inspect-container-log-storage
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-log-storage"

# Step 1: Inspect LogPath and byte size of log-storage-demo
student_exec \
  --step-name "Record LogPath and byte size to storage.txt" \
  --cmd "LP=\$(docker inspect --format '{{.LogPath}}' log-storage-demo) && echo \"\$LP \$(stat -c '%s' \"\$LP\")\" > \$HOME/log-labs/log-storage/storage.txt" \
  --expect-exit-code 0

# Step 2: Verify storage.txt contents
student_exec \
  --step-name "Verify storage.txt contents" \
  --cmd "cat \$HOME/log-labs/log-storage/storage.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "json.log"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container log storage path and size inspected."

