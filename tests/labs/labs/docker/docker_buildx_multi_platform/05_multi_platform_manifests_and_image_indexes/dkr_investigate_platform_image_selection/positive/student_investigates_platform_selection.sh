#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Platform Image Selection
# Module: docker-buildx-multi-platform
# Section: 05-multi-platform-manifests-and-image-indexes
# Lab ID: dkr-investigate-platform-image-selection
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-platform-image-selection"

# Step 1: Extract amd64 and arm64 manifest digests from raw OCI index
student_exec \
  --step-name "Extract per-platform digests to digests.txt" \
  --cmd "docker buildx imagetools inspect --raw localhost:5000/mp-select:1.0 | jq -r '.manifests[] | select(.platform.architecture==\"amd64\" or .platform.architecture==\"arm64\") | \"\(.platform.architecture)=\(.digest)\"' > \$HOME/bx-labs/plat-select/digests.txt" \
  --expect-exit-code 0

# Step 2: Verify digests.txt contents
student_exec \
  --step-name "Verify digests.txt contents" \
  --cmd "cat \$HOME/bx-labs/plat-select/digests.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "arm64=sha256:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Platform manifest digests verified."

