#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Signs Container Image with Cosign
# Module: docker-image-security-and-supply-chain
# Section: 04-image-signing-and-provenance
# Lab ID: dkr-sign-container-image-with-cosign
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-sign-container-image-with-cosign"

# Step 1: Generate disposable Cosign key pair
student_exec \
  --step-name "Generate Cosign key pair" \
  --cmd "docker run --rm -e COSIGN_PASSWORD='' -v \$HOME/sc-labs/cosign-sign:/keys -w /keys gcr.io/projectsigstore/cosign:v2.2.4 generate-key-pair" \
  --expect-exit-code 0

# Step 2: Sign localhost:5000/sc-signed:1.0
student_exec \
  --step-name "Sign localhost:5000/sc-signed:1.0 with Cosign" \
  --cmd "docker run --rm --network host -e COSIGN_PASSWORD='' -v \$HOME/sc-labs/cosign-sign:/keys gcr.io/projectsigstore/cosign:v2.2.4 sign --yes --key /keys/cosign.key --allow-insecure-registry localhost:5000/sc-signed:1.0" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image localhost:5000/sc-signed:1.0 signed and verified with Cosign."

