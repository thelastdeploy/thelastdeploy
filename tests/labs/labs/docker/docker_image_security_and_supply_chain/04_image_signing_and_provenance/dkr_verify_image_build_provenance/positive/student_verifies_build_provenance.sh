#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Image Build Provenance
# Module: docker-image-security-and-supply-chain
# Section: 04-image-signing-and-provenance
# Lab ID: dkr-verify-image-build-provenance
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-image-build-provenance"

# Step 1: Export Provenance JSON to provenance.json
student_exec \
  --step-name "Export Provenance JSON to provenance.json" \
  --cmd "docker buildx imagetools inspect --format '{{json .Provenance}}' localhost:5000/sc-prov-check:1.0 > \$HOME/sc-labs/prov-verify/provenance.json" \
  --expect-exit-code 0

# Step 2: Verify provenance.json is a non-empty JSON object
student_exec \
  --step-name "Verify provenance.json contents" \
  --cmd "jq 'type' \$HOME/sc-labs/prov-verify/provenance.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "object"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image build provenance inspected and exported."

