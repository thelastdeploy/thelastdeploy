#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Container with Non-Root User
# Module: docker-container-hardening
# Section: 02-user-identity-and-filesystem-security
# Lab ID: dkr-run-container-with-non-root-user
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-container-with-non-root-user"

# Step 1: Start hrd-nonroot with --user 10001
student_exec \
  --step-name "Run hrd-nonroot with --user 10001" \
  --cmd "docker run -d --name hrd-nonroot --user 10001 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify id -u inside hrd-nonroot is 10001
student_exec \
  --step-name "Verify UID inside hrd-nonroot" \
  --cmd "docker exec hrd-nonroot id -u" \
  --expect-exit-code 0 \
  --expect-stdout-contains "10001"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'hrd-nonroot' running as UID 10001."
