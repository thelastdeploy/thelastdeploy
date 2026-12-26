#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Provides Writable Tmpfs Directories
# Module: docker-container-hardening
# Section: 02-user-identity-and-filesystem-security
# Lab ID: dkr-provide-writable-tmpfs-directories
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-provide-writable-tmpfs-directories"

# Step 1: Start hrd-tmpfs-app with --read-only and --tmpfs /var/run/app
student_exec \
  --step-name "Run hrd-tmpfs-app with --read-only and scoped --tmpfs" \
  --cmd "docker run -d --name hrd-tmpfs-app --read-only --tmpfs /var/run/app:rw,noexec,nosuid,size=8m alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify /var/run/app is writable
student_exec \
  --step-name "Verify /var/run/app is writable" \
  --cmd "docker exec hrd-tmpfs-app touch /var/run/app/pidfile" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Scoped writable tmpfs configured alongside --read-only."
