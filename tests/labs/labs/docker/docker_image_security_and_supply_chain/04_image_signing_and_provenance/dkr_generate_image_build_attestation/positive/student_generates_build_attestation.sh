#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Generates Image Build Attestation
# Module: docker-image-security-and-supply-chain
# Section: 04-image-signing-and-provenance
# Lab ID: dkr-generate-image-build-attestation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-generate-image-build-attestation"

# Step 1: Build and push localhost:5000/sc-provenance:1.0 with --provenance=true
student_exec \
  --step-name "Build and push image with --provenance=true" \
  --cmd "cd \$HOME/sc-labs/prov-gen && docker buildx build --provenance=true --push -t localhost:5000/sc-provenance:1.0 ." \
  --expect-exit-code 0

# Step 2: Inspect provenance attestation
student_exec \
  --step-name "Inspect provenance attestation" \
  --cmd "docker buildx imagetools inspect --format '{{json .Provenance}}' localhost:5000/sc-provenance:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "SLSA"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image build provenance attestation generated and pushed."

