#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Audits Docker Group Membership
# Module: docker-security-fundamentals
# Section: 02-daemon-access-and-trust-boundaries
# Lab ID: dkr-audit-docker-group-membership
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-audit-docker-group-membership"

# Step 1: Query docker group entry and save to docker-group.txt
student_exec \
  --step-name "Save getent group docker to docker-group.txt" \
  --cmd "getent group docker > \$HOME/sec-labs/group-audit/docker-group.txt" \
  --expect-exit-code 0

# Step 2: Verify docker-group.txt contents
student_exec \
  --step-name "Verify docker-group.txt contents" \
  --cmd "cat \$HOME/sec-labs/group-audit/docker-group.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: docker group membership audited."

