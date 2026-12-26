#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Audits Container Security Configuration
# Module: docker-security-fundamentals
# Section: 06-image-and-container-security-assessment
# Lab ID: dkr-audit-container-security-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-audit-container-security-configuration"

# Step 1: Inspect sec-audit-target security fields and save to audit.txt
student_exec \
  --step-name "Save sec-audit-target security configuration to audit.txt" \
  --cmd "docker inspect --format 'priv={{.HostConfig.Privileged}} ro={{.HostConfig.ReadonlyRootfs}} capdrop={{.HostConfig.CapDrop}} secopt={{.HostConfig.SecurityOpt}}' sec-audit-target > \$HOME/sec-labs/ctr-audit/audit.txt" \
  --expect-exit-code 0

# Step 2: Verify audit.txt contents
student_exec \
  --step-name "Verify audit.txt contents" \
  --cmd "cat \$HOME/sec-labs/ctr-audit/audit.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ro=true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container security configuration audited."

