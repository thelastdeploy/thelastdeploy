#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Emulation and Cross-Compilation
# Module: docker-buildx-multi-platform
# Section: 04-emulation-and-cross-compilation
# Lab ID: dkr-compare-emulation-and-cross-compilation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-emulation-and-cross-compilation"

# Step 1: Build Dockerfile.cross for linux/amd64 and linux/arm64
student_exec \
  --step-name "Build Dockerfile.cross multi-platform OCI archive" \
  --cmd "cd \$HOME/bx-labs/compare-strategy && docker buildx build -f Dockerfile.cross --platform linux/amd64,linux/arm64 --output type=oci,dest=./cross.tar ." \
  --expect-exit-code 0

# Step 2: Record strategy=BUILDPLATFORM in comparison.txt
student_exec \
  --step-name "Write comparison.txt" \
  --cmd "echo 'strategy=BUILDPLATFORM' > \$HOME/bx-labs/compare-strategy/comparison.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cross-compilation strategy built and compared."

