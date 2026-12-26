#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Exports SBOM in CycloneDX Format
# Module: docker-image-security-and-supply-chain
# Section: 03-software-bill-of-materials
# Lab ID: dkr-export-sbom-in-cyclonedx-format
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-export-sbom-in-cyclonedx-format"

# Step 1: Export CycloneDX JSON SBOM for sc-cdx-img:1.0
student_exec \
  --step-name "Export CycloneDX JSON SBOM for sc-cdx-img:1.0" \
  --cmd "docker run --rm -v /var/run/docker.sock:/var/run/docker.sock anchore/syft:v1.3.0 sc-cdx-img:1.0 -o cyclonedx-json > \$HOME/sc-labs/sbom-cdx/cdx.json" \
  --expect-exit-code 0

# Step 2: Verify bomFormat is CycloneDX
student_exec \
  --step-name "Verify cdx.json bomFormat" \
  --cmd "jq -r '.bomFormat' \$HOME/sc-labs/sbom-cdx/cdx.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "CycloneDX"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: CycloneDX SBOM exported."

