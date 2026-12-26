#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures BuildKit Builder Instance
# Module: docker-buildkit
# Section: 02-enabling-and-configuring-buildkit
# Lab ID: dkr-configure-buildkit-builder-instance
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-buildkit-builder-instance"

# Step 1: Create bk-dev-builder with docker-container driver and set as active
student_exec \
  --step-name "Create bk-dev-builder using docker-container driver and set active" \
  --cmd "docker buildx create --name bk-dev-builder --driver docker-container --use" \
  --expect-exit-code 0

# Step 2: Verify bk-dev-builder is active in docker buildx ls
student_exec \
  --step-name "Verify bk-dev-builder is active in docker buildx ls" \
  --cmd "docker buildx ls" \
  --expect-exit-code 0 \
  --expect-stdout-contains "bk-dev-builder*"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Builder 'bk-dev-builder' created and set as active."
