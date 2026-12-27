#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Switches Buildx Builder Instance
# Module: docker-buildx-multi-platform
# Section: 02-buildx-builders-and-drivers
# Lab ID: dkr-switch-buildx-builder-instance
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-switch-buildx-builder-instance"

# Step 1: Switch active Buildx builder to mp-switch-target
student_exec \
  --step-name "Switch active builder to mp-switch-target" \
  --cmd "docker buildx use mp-switch-target" \
  --expect-exit-code 0

# Step 2: Verify mp-switch-target is marked active in docker buildx ls
student_exec \
  --step-name "Verify active builder in docker buildx ls" \
  --cmd "docker buildx ls" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mp-switch-target*"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Switched active Buildx builder to 'mp-switch-target'."

