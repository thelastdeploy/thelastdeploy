#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies OCI Image Index Platform Entries
# Module: docker-buildx-multi-platform
# Section: 05-multi-platform-manifests-and-image-indexes
# Lab ID: dkr-verify-oci-image-index-platform-entries
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-oci-image-index-platform-entries"

# Step 1: Fetch raw OCI Image Index JSON
student_exec \
  --step-name "Fetch raw OCI index JSON" \
  --cmd "docker buildx imagetools inspect --raw localhost:5000/mp-index:1.0 > \$HOME/bx-labs/index-verify/raw-index.json" \
  --expect-exit-code 0

# Step 2: Extract mediaType into index-summary.txt
student_exec \
  --step-name "Extract mediaType to index-summary.txt" \
  --cmd "jq -r .mediaType \$HOME/bx-labs/index-verify/raw-index.json > \$HOME/bx-labs/index-verify/index-summary.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Raw OCI image index verified."

