#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures QEMU Build Emulation
# Module: docker-buildx-multi-platform
# Section: 04-emulation-and-cross-compilation
# Lab ID: dkr-configure-qemu-build-emulation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-qemu-build-emulation"

# Step 1: Bootstrap builder and save supported Platforms line to qemu-status.txt
student_exec \
  --step-name "Inspect builder platforms and save qemu-status.txt" \
  --cmd "docker buildx inspect --bootstrap | grep '^Platforms:' > \$HOME/bx-labs/qemu/qemu-status.txt" \
  --expect-exit-code 0

# Step 2: Verify qemu-status.txt contents
student_exec \
  --step-name "Verify qemu-status.txt contents" \
  --cmd "cat \$HOME/bx-labs/qemu/qemu-status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Platforms:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Buildx platform/emulation status inspected and recorded."

