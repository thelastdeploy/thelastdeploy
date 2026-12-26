#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Evaluates Image Against Security Policy
# Module: docker-image-security-and-supply-chain
# Section: 06-image-policy-and-compliance
# Lab ID: dkr-evaluate-image-against-security-policy
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-evaluate-image-against-security-policy"

# Step 1: Inspect Config.User on sc-pol-good:1.0 and sc-pol-bad:1.0
student_exec \
  --step-name "Inspect Config.User on sc-pol-good and sc-pol-bad" \
  --cmd "docker image inspect --format '{{.Config.User}}' sc-pol-good:1.0 sc-pol-bad:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "10001:10001"

# Step 2: Record policy evaluation results in results.txt
student_exec \
  --step-name "Write policy evaluation results to results.txt" \
  --cmd "printf 'sc-pol-good=PASS\nsc-pol-bad=FAIL\n' > \$HOME/sc-labs/policy-eval/results.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Images evaluated against security policy."

