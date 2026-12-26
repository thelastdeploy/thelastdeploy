#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Generates Image SBOM
# Module: docker-image-security-and-supply-chain
# Section: 03-software-bill-of-materials
# Lab ID: dkr-generate-image-sbom
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-generate-image-sbom"

# Step 1: Generate Syft JSON SBOM for sc-sbom-img:1.0
student_exec \
  --step-name "Generate Syft JSON SBOM for sc-sbom-img:1.0" \
  --cmd "docker run --rm -v /var/run/docker.sock:/var/run/docker.sock anchore/syft:v1.3.0 sc-sbom-img:1.0 -o syft-json > \$HOME/sc-labs/sbom-gen/sbom.json" \
  --expect-exit-code 0

# Step 2: Verify sbom.json has artifacts
student_exec \
  --step-name "Verify sbom.json artifact count" \
  --cmd "jq '.artifacts | length' \$HOME/sc-labs/sbom-gen/sbom.json" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Syft JSON SBOM generated for sc-sbom-img:1.0."

