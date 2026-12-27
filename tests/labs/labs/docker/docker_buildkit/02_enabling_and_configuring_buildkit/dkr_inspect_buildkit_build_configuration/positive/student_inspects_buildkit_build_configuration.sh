#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects BuildKit Build Configuration
# Module: docker-buildkit
# Section: 02-enabling-and-configuring-buildkit
# Lab ID: dkr-inspect-buildkit-build-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-buildkit-build-configuration"

# Step 1: Inspect active builder and save to builder-info.txt
student_exec \
  --step-name "Inspect active BuildKit builder and save to builder-info.txt" \
  --cmd "docker buildx inspect > \"\$HOME/bk-labs/inspect-bk/builder-info.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify Driver: and Status: fields in builder-info.txt
student_exec \
  --step-name "Verify Driver and Status in builder-info.txt" \
  --cmd "cat \"\$HOME/bk-labs/inspect-bk/builder-info.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Driver:"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit builder configuration inspected and saved"
