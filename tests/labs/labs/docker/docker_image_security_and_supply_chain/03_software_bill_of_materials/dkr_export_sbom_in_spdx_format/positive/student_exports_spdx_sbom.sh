#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Exports SBOM in SPDX Format
# Module: docker-image-security-and-supply-chain
# Section: 03-software-bill-of-materials
# Lab ID: dkr-export-sbom-in-spdx-format
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-export-sbom-in-spdx-format"

# Step 1: Export SPDX JSON SBOM for sc-spdx-img:1.0
student_exec \
  --step-name "Export SPDX JSON SBOM for sc-spdx-img:1.0" \
  --cmd "docker run --rm -v /var/run/docker.sock:/var/run/docker.sock anchore/syft:v1.3.0 sc-spdx-img:1.0 -o spdx-json > \$HOME/sc-labs/sbom-spdx/spdx.json" \
  --expect-exit-code 0

# Step 2: Verify spdxVersion is present
student_exec \
  --step-name "Verify spdx.json spdxVersion" \
  --cmd "jq -r '.spdxVersion' \$HOME/sc-labs/sbom-spdx/spdx.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "SPDX"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: SPDX SBOM exported."

