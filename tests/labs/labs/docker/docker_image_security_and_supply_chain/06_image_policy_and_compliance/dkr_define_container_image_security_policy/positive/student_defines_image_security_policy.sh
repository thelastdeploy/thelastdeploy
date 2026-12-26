#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Defines Container Image Security Policy
# Module: docker-image-security-and-supply-chain
# Section: 06-image-policy-and-compliance
# Lab ID: dkr-define-container-image-security-policy
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-define-container-image-security-policy"

# Step 1: Create policy.json with required security policy fields
student_exec \
  --step-name "Create policy.json" \
  --cmd "cat <<'EOF' > \$HOME/sc-labs/policy-def/policy.json
{
  \"max_critical\": 0,
  \"require_non_root\": true,
  \"allowed_registries\": [\"localhost:5000\"]
}
EOF" \
  --expect-exit-code 0

# Step 2: Validate policy.json with jq
student_exec \
  --step-name "Validate policy.json with jq" \
  --cmd "jq -e '.require_non_root == true' \$HOME/sc-labs/policy-def/policy.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container image security policy defined."

