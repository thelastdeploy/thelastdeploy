#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Security Baseline Compliance
# Module: docker-security-fundamentals
# Section: 07-security-policy-and-hardening-baselines
# Lab ID: dkr-validate-security-baseline-compliance
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-security-baseline-compliance"

# Step 1: Inspect sec-svc-a and sec-svc-b against baseline controls
student_exec \
  --step-name "Inspect sec-svc-a and sec-svc-b compliance" \
  --cmd "docker inspect --format '{{.Name}} user={{.Config.User}} ro={{.HostConfig.ReadonlyRootfs}} drop={{.HostConfig.CapDrop}} secopt={{.HostConfig.SecurityOpt}}' sec-svc-a sec-svc-b" \
  --expect-exit-code 0 \
  --expect-stdout-contains "10001:10001"

# Step 2: Record compliance results in compliance-report.txt
student_exec \
  --step-name "Write compliance-report.txt" \
  --cmd "printf 'sec-svc-a=COMPLIANT\nsec-svc-b=NON_COMPLIANT\n' > \$HOME/sec-labs/compliance/compliance-report.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Security baseline compliance validated."
