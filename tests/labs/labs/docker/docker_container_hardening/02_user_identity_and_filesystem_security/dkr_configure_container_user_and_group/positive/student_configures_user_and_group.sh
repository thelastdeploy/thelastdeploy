#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container User and Group
# Module: docker-container-hardening
# Section: 02-user-identity-and-filesystem-security
# Lab ID: dkr-configure-container-user-and-group
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-user-and-group"

# Step 1: Start hrd-uid-gid with --user 10001:20002
student_exec \
  --step-name "Run hrd-uid-gid with --user 10001:20002" \
  --cmd "docker run -d --name hrd-uid-gid --user 10001:20002 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify id -u and id -g inside hrd-uid-gid
student_exec \
  --step-name "Verify UID and GID inside hrd-uid-gid" \
  --cmd "docker exec hrd-uid-gid sh -c 'echo \$(id -u):\$(id -g)'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "10001:20002"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container 'hrd-uid-gid' running as 10001:20002."
