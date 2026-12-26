#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Image Tags and Digests
# Module: docker-registry-and-image-distribution
# Section: 05-image-digests-and-distribution
# Lab ID: dkr-compare-image-tags-and-digests
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-image-tags-and-digests"

# Step 1: Inspect RepoDigests for v1 and v2
student_exec \
  --step-name "Inspect RepoDigests for app:v1 and app:v2" \
  --cmd "docker image inspect localhost:5000/dist/app:v1 --format '{{index .RepoDigests 0}}' && docker image inspect localhost:5000/dist/app:v2 --format '{{index .RepoDigests 0}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "@sha256:"

# Step 2: Save both sha256 digests to compare_digests.txt
student_exec \
  --step-name "Write v1_digest and v2_digest to compare_digests.txt" \
  --cmd "mkdir -p \"\$HOME/reg-labs\" && printf 'v1_digest=%s\nv2_digest=%s\n' \"\$(docker image inspect localhost:5000/dist/app:v1 --format '{{index .RepoDigests 0}}' | cut -d'@' -f2)\" \"\$(docker image inspect localhost:5000/dist/app:v2 --format '{{index .RepoDigests 0}}' | cut -d'@' -f2)\" > \"\$HOME/reg-labs/compare_digests.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify compare_digests.txt
student_exec \
  --step-name "Verify compare_digests.txt contents" \
  --cmd "cat \"\$HOME/reg-labs/compare_digests.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v2_digest=sha256:"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image tags and digests compared accurately."

