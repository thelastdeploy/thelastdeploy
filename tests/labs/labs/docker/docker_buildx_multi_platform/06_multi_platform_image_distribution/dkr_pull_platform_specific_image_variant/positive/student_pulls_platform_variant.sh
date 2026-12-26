#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pulls Platform-Specific Image Variant
# Module: docker-buildx-multi-platform
# Section: 06-multi-platform-image-distribution
# Lab ID: dkr-pull-platform-specific-image-variant
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pull-platform-specific-image-variant"

# Step 1: Pull linux/arm64 variant explicitly
student_exec \
  --step-name "Pull linux/arm64 variant of pull-test:1.0" \
  --cmd "docker pull --platform linux/arm64 localhost:5000/pull-test:1.0" \
  --expect-exit-code 0

# Step 2: Inspect pulled image architecture and write to pulled-arch.txt
student_exec \
  --step-name "Record pulled image architecture" \
  --cmd "docker image inspect --format '{{.Os}}/{{.Architecture}}' localhost:5000/pull-test:1.0 > \$HOME/bx-labs/pull-variant/pulled-arch.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Pulled linux/arm64 variant from multi-platform tag."

