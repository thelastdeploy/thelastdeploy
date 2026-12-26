#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pushes Multi-Platform Image to Registry
# Module: docker-buildx-multi-platform
# Section: 06-multi-platform-image-distribution
# Lab ID: dkr-push-multi-platform-image-to-registry
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-push-multi-platform-image-to-registry"

# Step 1: Build and push multi-platform image to local registry
student_exec \
  --step-name "Build and push localhost:5000/app-multi:1.0" \
  --cmd "cd \$HOME/bx-labs/push-reg && docker buildx build --platform linux/amd64,linux/arm64 --push -t localhost:5000/app-multi:1.0 ." \
  --expect-exit-code 0

# Step 2: Inspect pushed multi-platform manifest
student_exec \
  --step-name "Verify pushed multi-platform manifest" \
  --cmd "docker buildx imagetools inspect localhost:5000/app-multi:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "linux/arm64"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-platform image pushed to local registry."

