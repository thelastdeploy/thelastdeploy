#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Multi-Platform Registry Artifacts
# Module: docker-buildx-multi-platform
# Section: 06-multi-platform-image-distribution
# Lab ID: dkr-verify-multi-platform-registry-artifacts
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-multi-platform-registry-artifacts"

# Step 1: Query local registry catalog and dist-app tags list
student_exec \
  --step-name "Query local registry catalog and tags" \
  --cmd "curl -fsS http://localhost:5000/v2/_catalog > \$HOME/bx-labs/reg-verify/registry-check.txt && curl -fsS http://localhost:5000/v2/dist-app/tags/list >> \$HOME/bx-labs/reg-verify/registry-check.txt" \
  --expect-exit-code 0

# Step 2: Verify registry-check.txt contents
student_exec \
  --step-name "Verify registry-check.txt contents" \
  --cmd "cat \$HOME/bx-labs/reg-verify/registry-check.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dist-app"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Local registry catalog and tags verified for multi-platform artifact."

