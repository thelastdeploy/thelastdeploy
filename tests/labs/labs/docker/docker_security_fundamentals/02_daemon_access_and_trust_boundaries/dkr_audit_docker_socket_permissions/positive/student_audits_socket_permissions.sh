#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Audits Docker Socket Permissions
# Module: docker-security-fundamentals
# Section: 02-daemon-access-and-trust-boundaries
# Lab ID: dkr-audit-docker-socket-permissions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-audit-docker-socket-permissions"

# Step 1: Inspect /var/run/docker.sock permissions and ownership
student_exec \
  --step-name "Save /var/run/docker.sock permissions to socket-audit.txt" \
  --cmd "stat -c '%a %U:%G' /var/run/docker.sock > \$HOME/sec-labs/socket-perms/socket-audit.txt" \
  --expect-exit-code 0

# Step 2: Verify socket-audit.txt contents
student_exec \
  --step-name "Verify socket-audit.txt contents" \
  --cmd "cat \$HOME/sec-labs/socket-perms/socket-audit.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "root:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: /var/run/docker.sock permissions audited."

