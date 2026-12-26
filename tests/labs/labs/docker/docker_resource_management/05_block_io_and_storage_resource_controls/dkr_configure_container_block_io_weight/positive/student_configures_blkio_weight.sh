#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Block I/O Weight
# Module: docker-resource-management
# Section: 05-block-io-and-storage-resource-controls
# Lab ID: dkr-configure-container-block-io-weight
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-block-io-weight"

# Step 1: Start res-blkio-weight with --blkio-weight=300 (or record unsupported if io cgroup unavailable)
student_exec \
  --step-name "Run res-blkio-weight with --blkio-weight=300 or record status" \
  --cmd "if docker run -d --name res-blkio-weight --blkio-weight=300 alpine:3.18.5 sleep infinity 2>/dev/null; then echo 'supported' > \$HOME/res-labs/blkio-weight/status.txt; else echo 'unsupported' > \$HOME/res-labs/blkio-weight/status.txt; fi" \
  --expect-exit-code 0

# Step 2: Verify status.txt was recorded
student_exec \
  --step-name "Verify status.txt contents" \
  --cmd "cat \$HOME/res-labs/blkio-weight/status.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS:"

