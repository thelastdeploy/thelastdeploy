#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Image Platform and Manifest
# Module: docker-image-security-and-supply-chain
# Section: 05-secure-image-distribution
# Lab ID: dkr-verify-image-platform-and-manifest
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-image-platform-and-manifest"

# Step 1: Inspect Os/Architecture on sc-plat:1.0
student_exec \
  --step-name "Inspect Os/Architecture of sc-plat:1.0" \
  --cmd "docker image inspect --format '{{.Os}}/{{.Architecture}}' sc-plat:1.0 > \$HOME/sc-labs/plat-verify/platform.txt" \
  --expect-exit-code 0

# Step 2: Verify platform.txt contents
student_exec \
  --step-name "Verify platform.txt contents" \
  --cmd "cat \$HOME/sc-labs/plat-verify/platform.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "linux/"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image OS/Architecture verified."

