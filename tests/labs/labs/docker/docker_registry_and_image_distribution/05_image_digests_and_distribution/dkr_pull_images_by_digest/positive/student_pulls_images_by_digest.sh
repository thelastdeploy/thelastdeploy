#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pulls Images by Digest
# Module: docker-registry-and-image-distribution
# Section: 05-image-digests-and-distribution
# Lab ID: dkr-pull-images-by-digest
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pull-images-by-digest"

# Step 1: Read pinned_digest.txt
student_exec \
  --step-name "Read pinned digest from pinned_digest.txt" \
  --cmd "cat \"\$HOME/reg-labs/pinned_digest.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

# Step 2: Pull image by immutable digest
student_exec \
  --step-name "Pull localhost:5000/dist/pinned by digest" \
  --cmd "docker pull \"localhost:5000/dist/pinned@\$(cat \"\$HOME/reg-labs/pinned_digest.txt\")\"" \
  --expect-exit-code 0

# Step 3: Self-verify image is present by digest
student_exec \
  --step-name "Verify image exists locally by digest" \
  --cmd "docker image inspect \"localhost:5000/dist/pinned@\$(cat \"\$HOME/reg-labs/pinned_digest.txt\")\" --format '{{.Id}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image pulled by immutable digest."

