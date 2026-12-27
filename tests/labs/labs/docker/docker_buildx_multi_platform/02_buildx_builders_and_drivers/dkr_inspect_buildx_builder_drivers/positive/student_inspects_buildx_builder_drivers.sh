#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Buildx Builder Drivers
# Module: docker-buildx-multi-platform
# Section: 02-buildx-builders-and-drivers
# Lab ID: dkr-inspect-buildx-builder-drivers
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-buildx-builder-drivers"

# Step 1: Inspect the default and mp-inspect-builder instances
student_exec \
  --step-name "Inspect default and mp-inspect-builder drivers" \
  --cmd "docker buildx inspect default && docker buildx inspect mp-inspect-builder" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker-container"

# Step 2: Record driver types to driver-report.txt
student_exec \
  --step-name "Write driver-report.txt" \
  --cmd "printf 'default=docker\nmp-inspect-builder=docker-container\n' > \$HOME/bx-labs/drivers/driver-report.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Buildx builder drivers inspected and recorded."

