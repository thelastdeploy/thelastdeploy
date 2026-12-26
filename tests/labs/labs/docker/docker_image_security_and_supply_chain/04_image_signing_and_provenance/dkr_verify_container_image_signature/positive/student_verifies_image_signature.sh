#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Container Image Signature
# Module: docker-image-security-and-supply-chain
# Section: 04-image-signing-and-provenance
# Lab ID: dkr-verify-container-image-signature
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-container-image-signature"

# Step 1: Verify localhost:5000/sc-verified:1.0 signature and save JSON output
student_exec \
  --step-name "Verify Cosign signature and save verify-result.json" \
  --cmd "docker run --rm --network host -v \$HOME/sc-labs/cosign-verify:/keys gcr.io/projectsigstore/cosign:v2.2.4 verify --key /keys/cosign.pub --allow-insecure-registry localhost:5000/sc-verified:1.0 > \$HOME/sc-labs/cosign-verify/verify-result.json" \
  --expect-exit-code 0

# Step 2: Verify verify-result.json contains docker-reference
student_exec \
  --step-name "Verify verify-result.json contents" \
  --cmd "jq -r '.[0].critical.identity.\"docker-reference\"' \$HOME/sc-labs/cosign-verify/verify-result.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sc-verified"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cosign image signature verified and recorded."

