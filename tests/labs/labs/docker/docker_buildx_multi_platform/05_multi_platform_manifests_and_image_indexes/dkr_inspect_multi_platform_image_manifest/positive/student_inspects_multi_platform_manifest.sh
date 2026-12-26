#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Multi-Platform Image Manifest
# Module: docker-buildx-multi-platform
# Section: 05-multi-platform-manifests-and-image-indexes
# Lab ID: dkr-inspect-multi-platform-image-manifest
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-multi-platform-image-manifest"

# Step 1: Inspect multi-platform image manifest and save output
student_exec \
  --step-name "Inspect localhost:5000/mp-inspect:1.0 manifest" \
  --cmd "docker buildx imagetools inspect localhost:5000/mp-inspect:1.0 > \$HOME/bx-labs/manifests/manifest-inspect.txt" \
  --expect-exit-code 0

# Step 2: Verify both platforms appear in manifest-inspect.txt
student_exec \
  --step-name "Verify platforms in manifest-inspect.txt" \
  --cmd "cat \$HOME/bx-labs/manifests/manifest-inspect.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "linux/arm64"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-platform image manifest inspected."

