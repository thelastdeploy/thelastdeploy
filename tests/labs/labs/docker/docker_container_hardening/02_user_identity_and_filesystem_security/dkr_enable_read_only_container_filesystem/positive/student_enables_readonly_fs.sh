#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Enables Read-Only Container Filesystem
# Module: docker-container-hardening
# Section: 02-user-identity-and-filesystem-security
# Lab ID: dkr-enable-read-only-container-filesystem
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-enable-read-only-container-filesystem"

# Step 1: Start hrd-ro-fs with --read-only
student_exec \
  --step-name "Run hrd-ro-fs with --read-only" \
  --cmd "docker run -d --name hrd-ro-fs --read-only alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify write to /etc fails
student_exec \
  --step-name "Verify write to /etc is rejected" \
  --cmd "docker exec hrd-ro-fs touch /etc/ro-test" \
  --expect-exit-code 1

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Read-only container filesystem enabled on 'hrd-ro-fs'."
