#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Image Compliance Report
# Module: docker-image-security-and-supply-chain
# Section: 06-image-policy-and-compliance
# Lab ID: dkr-build-image-compliance-report
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-image-compliance-report"

# Step 1: Generate compliance-report.json from inputs.json using jq
student_exec \
  --step-name "Generate compliance-report.json from inputs.json" \
  --cmd "jq '{image: .image, critical_count: ([.vulnerabilities[] | select(.severity==\"CRITICAL\")] | length), status: (if ([.vulnerabilities[] | select(.severity==\"CRITICAL\")] | length) > 0 then \"NON_COMPLIANT\" else \"COMPLIANT\" end)}' \$HOME/sc-labs/compliance/inputs.json > \$HOME/sc-labs/compliance/compliance-report.json" \
  --expect-exit-code 0

# Step 2: Verify compliance-report.json contents
student_exec \
  --step-name "Verify compliance-report.json contents" \
  --cmd "cat \$HOME/sc-labs/compliance/compliance-report.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "NON_COMPLIANT"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image compliance report generated."

