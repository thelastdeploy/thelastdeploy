#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Image for amd64 and arm64
# Module: docker-buildx-multi-platform
# Section: 03-platforms-and-cross-platform-builds
# Lab ID: dkr-build-image-for-amd64-and-arm64
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-image-for-amd64-and-arm64"

# Step 1: Build multi-platform OCI archive for linux/amd64 and linux/arm64
student_exec \
  --step-name "Build multi-platform OCI archive" \
  --cmd "cd \$HOME/bx-labs/amd64-arm64 && docker buildx build --platform linux/amd64,linux/arm64 --output type=oci,dest=./out.tar -t mp-demo:1.0 ." \
  --expect-exit-code 0

# Step 2: Verify out.tar exists
student_exec \
  --step-name "Verify out.tar exists" \
  --cmd "ls -lh \$HOME/bx-labs/amd64-arm64/out.tar" \
  --expect-exit-code 0 \
  --expect-stdout-contains "out.tar"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-platform OCI archive built for linux/amd64 and linux/arm64."

