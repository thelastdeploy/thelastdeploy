#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pulls Images from Registry
# Module: docker-registry-and-image-distribution
# Section: 03-pulling-and-pushing-images
# Lab ID: dkr-pull-images-from-registry
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pull-images-from-registry"

# Step 1: Verify local registry is running and hosting demo/alpine
student_exec \
  --step-name "Check local-registry and query demo/alpine tags" \
  --cmd "curl -sf http://localhost:5000/v2/demo/alpine/tags/list" \
  --expect-exit-code 0 \
  --expect-stdout-contains "3.18.5"

# Step 2: Pull localhost:5000/demo/alpine:3.18.5
student_exec \
  --step-name "Pull localhost:5000/demo/alpine:3.18.5" \
  --cmd "docker pull localhost:5000/demo/alpine:3.18.5" \
  --expect-exit-code 0

# Step 3: Self-verify image is present locally
student_exec \
  --step-name "Verify pulled image locally" \
  --cmd "docker image inspect localhost:5000/demo/alpine:3.18.5 --format '{{.RepoTags}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "localhost:5000/demo/alpine:3.18.5"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image pulled from local registry."

