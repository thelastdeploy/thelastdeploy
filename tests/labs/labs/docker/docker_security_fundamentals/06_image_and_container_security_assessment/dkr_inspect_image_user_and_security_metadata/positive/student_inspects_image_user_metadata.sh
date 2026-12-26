#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Image User and Security Metadata
# Module: docker-security-fundamentals
# Section: 06-image-and-container-security-assessment
# Lab ID: dkr-inspect-image-user-and-security-metadata
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-image-user-and-security-metadata"

# Step 1: Inspect Config.User on sec-root-img:1.0 and sec-nonroot-img:1.0
student_exec \
  --step-name "Record image Config.User metadata to user-audit.txt" \
  --cmd "docker image inspect --format 'sec-root-img={{.Config.User}}' sec-root-img:1.0 > \$HOME/sec-labs/img-audit/user-audit.txt && docker image inspect --format 'sec-nonroot-img={{.Config.User}}' sec-nonroot-img:1.0 >> \$HOME/sec-labs/img-audit/user-audit.txt" \
  --expect-exit-code 0

# Step 2: Verify user-audit.txt contents
student_exec \
  --step-name "Verify user-audit.txt contents" \
  --cmd "cat \$HOME/sec-labs/img-audit/user-audit.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "10001:10001"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image User metadata inspected and recorded."

