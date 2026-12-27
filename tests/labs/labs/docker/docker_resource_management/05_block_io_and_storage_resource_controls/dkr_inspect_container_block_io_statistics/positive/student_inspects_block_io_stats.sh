#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Block I/O Statistics
# Module: docker-resource-management
# Section: 05-block-io-and-storage-resource-controls
# Lab ID: dkr-inspect-container-block-io-statistics
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-block-io-statistics"

# Step 1: Capture BlockIO stats for res-io-watch
student_exec \
  --step-name "Capture BlockIO stats to io-stats.txt" \
  --cmd "docker stats --no-stream --format '{{.Name}} {{.BlockIO}}' res-io-watch > \$HOME/res-labs/blkio-stats/io-stats.txt" \
  --expect-exit-code 0

# Step 2: Verify io-stats.txt contents
student_exec \
  --step-name "Verify io-stats.txt contents" \
  --cmd "cat \$HOME/res-labs/blkio-stats/io-stats.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "res-io-watch"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container BlockIO statistics inspected and recorded."

