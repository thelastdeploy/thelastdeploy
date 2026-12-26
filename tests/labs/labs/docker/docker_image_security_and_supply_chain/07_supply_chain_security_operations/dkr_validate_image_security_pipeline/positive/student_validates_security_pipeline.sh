#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Image Security Pipeline
# Module: docker-image-security-and-supply-chain
# Section: 07-supply-chain-security-operations
# Lab ID: dkr-validate-image-security-pipeline
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-image-security-pipeline"

# Step 1: Run Trivy scan and Syft CycloneDX SBOM export
student_exec \
  --step-name "Run Trivy scan and Syft CycloneDX SBOM export" \
  --cmd "docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.50.1 image --format json localhost:5000/sc-pipe:1.0 > \$HOME/sc-labs/pipeline/trivy.json
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock anchore/syft:v1.3.0 localhost:5000/sc-pipe:1.0 -o cyclonedx-json > \$HOME/sc-labs/pipeline/sbom.cdx.json" \
  --expect-exit-code 0

# Step 2: Sign and verify localhost:5000/sc-pipe:1.0 with Cosign
student_exec \
  --step-name "Sign and verify sc-pipe:1.0 with Cosign" \
  --cmd "docker run --rm --network host -e COSIGN_PASSWORD='' -v \$HOME/sc-labs/pipeline:/keys gcr.io/projectsigstore/cosign:v2.2.4 sign --yes --key /keys/cosign.key --allow-insecure-registry localhost:5000/sc-pipe:1.0
docker run --rm --network host -v \$HOME/sc-labs/pipeline:/keys gcr.io/projectsigstore/cosign:v2.2.4 verify --key /keys/cosign.pub --allow-insecure-registry localhost:5000/sc-pipe:1.0 > \$HOME/sc-labs/pipeline/cosign-verify.json" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: End-to-end Trivy + Syft + Cosign security pipeline validated."

