#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reviews Container Secret Mounts
# Module: docker-container-hardening
# Section: 06-network-and-secret-exposure-hardening
# Lab ID: dkr-review-container-secret-mounts
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-review-container-secret-mounts"

# Step 1: Inspect .Mounts on hrd-sec-mnt to confirm RW=false
student_exec \
  --step-name "Inspect .Mounts on hrd-sec-mnt" \
  --cmd "docker inspect --format '{{json .Mounts}}' hrd-sec-mnt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "\"RW\":false"

# Step 2: Write ro=true to mount-review.txt
student_exec \
  --step-name "Write ro=true to mount-review.txt" \
  --cmd "echo 'ro=true' > \$HOME/hrd-labs/sec-mnt/mount-review.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Read-only secret mount verified."

