#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Image SBOM Components
# Module: docker-image-security-and-supply-chain
# Section: 03-software-bill-of-materials
# Lab ID: dkr-inspect-image-sbom-components
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-image-sbom-components"

# Step 1: Extract <name>@<version> pairs from cdx.json
student_exec \
  --step-name "Extract SBOM components to components.txt" \
  --cmd "jq -r '.components[] | \"\(.name)@\(.version)\"' \$HOME/sc-labs/sbom-inspect/cdx.json > \$HOME/sc-labs/sbom-inspect/components.txt" \
  --expect-exit-code 0

# Step 2: Verify components.txt contents
student_exec \
  --step-name "Verify components.txt contents" \
  --cmd "cat \$HOME/sc-labs/sbom-inspect/components.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "openssl@3.1.4"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: CycloneDX SBOM components extracted."

