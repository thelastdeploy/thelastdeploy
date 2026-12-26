#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Filters Images by Reference
# Module: docker-cli-and-command-operations
# Section: 03-filtering-docker-resource-output
# Lab ID: dkr-filter-images-by-reference
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-filter-images-by-reference"

# Step 1: List images matching alpine:*
student_exec \
  --step-name "Filter images by reference alpine:*" \
  --cmd "docker images --filter reference='alpine:*'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cli-test"

# Step 2: Save formatted repository:tag list
student_exec \
  --step-name "Save sorted alpine image references to alpine_images.txt" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && docker images --filter reference='alpine:*' --format '{{.Repository}}:{{.Tag}}' | sort > \"\$HOME/docker-cli/alpine_images.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify alpine_images.txt
student_exec \
  --step-name "Verify alpine_images.txt contents" \
  --cmd "cat \"\$HOME/docker-cli/alpine_images.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "alpine:cli-test"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Images filtered by reference accurately."

