#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Registry Image Digests
# Module: docker-image-security-and-supply-chain
# Section: 05-secure-image-distribution
# Lab ID: dkr-inspect-registry-image-digests
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-registry-image-digests"

# Step 1: Inspect RepoDigests of localhost:5000/sc-digest:1.0
student_exec \
  --step-name "Resolve RepoDigest of localhost:5000/sc-digest:1.0" \
  --cmd "docker inspect --format '{{index .RepoDigests 0}}' localhost:5000/sc-digest:1.0 > \$HOME/sc-labs/digests/digest.txt" \
  --expect-exit-code 0

# Step 2: Verify digest.txt contents
student_exec \
  --step-name "Verify digest.txt contents" \
  --cmd "cat \$HOME/sc-labs/digests/digest.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "@sha256:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Immutable registry RepoDigest inspected and recorded."

