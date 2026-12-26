#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Missing Platform Image Variant
# Module: docker-buildx-multi-platform
# Section: 07-buildx-cache-and-troubleshooting
# Lab ID: dkr-diagnose-missing-platform-image-variant
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-missing-platform-image-variant"

# Step 1: Inspect broken-mp:1.0 to confirm missing arm64 variant
student_exec \
  --step-name "Inspect localhost:5000/broken-mp:1.0 manifest" \
  --cmd "docker buildx imagetools inspect localhost:5000/broken-mp:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "linux/amd64"

# Step 2: Rebuild and push both linux/amd64 and linux/arm64
student_exec \
  --step-name "Republish broken-mp:1.0 for amd64 and arm64" \
  --cmd "cd \$HOME/bx-labs/missing-variant && docker buildx build --platform linux/amd64,linux/arm64 --push -t localhost:5000/broken-mp:1.0 ." \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Missing linux/arm64 variant diagnosed and republished."

