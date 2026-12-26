#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Retags and Republishes Images
# Module: docker-registry-and-image-distribution
# Section: 03-pulling-and-pushing-images
# Lab ID: dkr-retag-and-republish-images
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-retag-and-republish-images"

# Step 1: Verify 1.0 tag is in local registry
student_exec \
  --step-name "Check app/api tags in local registry" \
  --cmd "curl -sf http://localhost:5000/v2/app/api/tags/list" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1.0"

# Step 2: Pull 1.0, retag as 1.1, and push 1.1
student_exec \
  --step-name "Pull 1.0, tag as 1.1, and push to localhost:5000" \
  --cmd "docker pull localhost:5000/app/api:1.0 && docker tag localhost:5000/app/api:1.0 localhost:5000/app/api:1.1 && docker push localhost:5000/app/api:1.1" \
  --expect-exit-code 0

# Step 3: Self-verify both 1.0 and 1.1 tags in registry
student_exec \
  --step-name "Verify both 1.0 and 1.1 tags exist in registry" \
  --cmd "curl -sf http://localhost:5000/v2/app/api/tags/list" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1.1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image retagged and republished as 1.1."

