#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Pulls Images by Immutable Digest
# Module: docker-image-security-and-supply-chain
# Section: 05-secure-image-distribution
# Lab ID: dkr-pull-images-by-immutable-digest
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pull-images-by-immutable-digest"

# Step 1: Pull image by @sha256 digest and record image ID to pulled-id.txt
student_exec \
  --step-name "Pull image by immutable digest and save pulled-id.txt" \
  --cmd "REF=\$(tr -d '\r\n' < \$HOME/sc-labs/pull-digest/expected-digest.txt)
docker pull \"\$REF\"
docker image inspect --format '{{.Id}}' \"\$REF\" > \$HOME/sc-labs/pull-digest/pulled-id.txt" \
  --expect-exit-code 0

# Step 2: Verify pulled-id.txt contains sha256:
student_exec \
  --step-name "Verify pulled-id.txt contents" \
  --cmd "cat \$HOME/sc-labs/pull-digest/pulled-id.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image pulled and verified by immutable SHA-256 digest."

