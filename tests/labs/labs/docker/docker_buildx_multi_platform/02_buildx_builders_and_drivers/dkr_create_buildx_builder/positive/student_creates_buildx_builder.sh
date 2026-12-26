#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Buildx Builder
# Module: docker-buildx-multi-platform
# Section: 02-buildx-builders-and-drivers
# Lab ID: dkr-create-buildx-builder
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-buildx-builder"

# Step 1: Create and bootstrap the docker-container Buildx builder
student_exec \
  --step-name "Create and bootstrap mp-container-builder" \
  --cmd "docker buildx create --name mp-container-builder --driver docker-container --driver-opt network=host --bootstrap" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mp-container-builder"

# Step 2: Inspect the builder to verify driver and running status
student_exec \
  --step-name "Inspect mp-container-builder" \
  --cmd "docker buildx inspect mp-container-builder" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker-container"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Buildx builder 'mp-container-builder' created and running."

