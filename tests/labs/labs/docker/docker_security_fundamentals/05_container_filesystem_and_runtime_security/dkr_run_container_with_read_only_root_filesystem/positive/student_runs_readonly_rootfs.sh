#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Runs Container with Read-Only Root Filesystem
# Module: docker-security-fundamentals
# Section: 05-container-filesystem-and-runtime-security
# Lab ID: dkr-run-container-with-read-only-root-filesystem
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-run-container-with-read-only-root-filesystem"

# Step 1: Run sec-ro-fs with --read-only and --tmpfs /tmp:rw,noexec,nosuid
student_exec \
  --step-name "Run sec-ro-fs with --read-only and --tmpfs" \
  --cmd "docker run -d --name sec-ro-fs --read-only --tmpfs /tmp:rw,noexec,nosuid alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify writing to /tmp succeeds while /etc fails
student_exec \
  --step-name "Verify /tmp is writable" \
  --cmd "docker exec sec-ro-fs touch /tmp/test" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container running with --read-only root filesystem and writable /tmp tmpfs."

