#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Supported Build Platforms
# Module: docker-buildx-multi-platform
# Section: 03-platforms-and-cross-platform-builds
# Lab ID: dkr-inspect-supported-build-platforms
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-supported-build-platforms"

# Step 1: Bootstrap active builder and record its supported Platforms line
student_exec \
  --step-name "Bootstrap builder and save supported platforms" \
  --cmd "docker buildx inspect --bootstrap | grep '^Platforms:' > \$HOME/bx-labs/platforms/supported.txt" \
  --expect-exit-code 0

# Step 2: Verify supported.txt contains linux/ platforms
student_exec \
  --step-name "Verify supported.txt contents" \
  --cmd "cat \$HOME/bx-labs/platforms/supported.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Platforms:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Supported Buildx platforms inspected and recorded."

