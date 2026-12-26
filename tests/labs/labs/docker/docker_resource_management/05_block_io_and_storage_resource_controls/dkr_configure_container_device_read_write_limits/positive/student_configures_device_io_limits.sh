#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container Device Read/Write Limits
# Module: docker-resource-management
# Section: 05-block-io-and-storage-resource-controls
# Lab ID: dkr-configure-container-device-read-write-limits
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-device-read-write-limits"

# Step 1: Discover block device and apply --device-read-bps / --device-write-bps (or record unsupported)
student_exec \
  --step-name "Run res-blkio-bps with device bps limits or record status" \
  --cmd "DEV=\$(lsblk -ndo PATH 2>/dev/null | head -n1 || true)
if [ -n \"\$DEV\" ] && docker run -d --name res-blkio-bps --device-read-bps=\"\${DEV}:1mb\" --device-write-bps=\"\${DEV}:1mb\" alpine:3.18.5 sleep infinity 2>/dev/null; then
  echo 'supported' > \$HOME/res-labs/blkio-bps/status.txt
else
  echo 'unsupported' > \$HOME/res-labs/blkio-bps/status.txt
fi" \
  --expect-exit-code 0

# Step 2: Verify status.txt was recorded
student_exec \
  --step-name "Verify status.txt contents" \
  --cmd "cat \$HOME/res-labs/blkio-bps/status.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS:"

