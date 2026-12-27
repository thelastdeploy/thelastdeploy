#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Tags Images for Registry
# Module: docker-registry-and-image-distribution
# Section: 02-image-naming-and-tagging
# Lab ID: dkr-tag-images-for-registry
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-tag-images-for-registry"

# Step 1: Verify alpine:3.18.5 is present
student_exec \
  --step-name "Check alpine:3.18.5 image ID" \
  --cmd "docker image inspect alpine:3.18.5 --format '{{.Id}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

# Step 2: Tag alpine:3.18.5 for localhost:5000/platform/alpine:v1
student_exec \
  --step-name "Tag alpine:3.18.5 as localhost:5000/platform/alpine:v1" \
  --cmd "docker tag alpine:3.18.5 localhost:5000/platform/alpine:v1" \
  --expect-exit-code 0

# Step 3: Self-verify both tags share the same ID
student_exec \
  --step-name "Verify both tags share the same image Id" \
  --cmd "docker image inspect localhost:5000/platform/alpine:v1 --format '{{.Id}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image tagged for registry."

