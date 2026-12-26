#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pushes Images to Registry
# Module: docker-registry-and-image-distribution
# Section: 03-pulling-and-pushing-images
# Lab ID: dkr-push-images-to-registry
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-push-images-to-registry"

# Step 1: Verify local registry is running
student_exec \
  --step-name "Check local-registry is up" \
  --cmd "curl -sf http://localhost:5000/v2/" \
  --expect-exit-code 0

# Step 2: Tag alpine:3.18.5 and push to localhost:5000
student_exec \
  --step-name "Tag and push localhost:5000/app/worker:1.0" \
  --cmd "docker tag alpine:3.18.5 localhost:5000/app/worker:1.0 && docker push localhost:5000/app/worker:1.0" \
  --expect-exit-code 0

# Step 3: Self-verify tag in registry v2 API
student_exec \
  --step-name "Verify 1.0 tag in registry API" \
  --cmd "curl -sf http://localhost:5000/v2/app/worker/tags/list" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1.0"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image pushed to local registry."

