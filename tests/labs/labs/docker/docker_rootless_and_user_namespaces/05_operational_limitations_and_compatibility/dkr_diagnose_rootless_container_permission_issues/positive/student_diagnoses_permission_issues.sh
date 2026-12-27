#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Rootless Container Permission Issues
# Module: docker-rootless-and-user-namespaces
# Section: 05-operational-limitations-and-compatibility
# Lab ID: dkr-diagnose-rootless-container-permission-issues
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-rootless-container-permission-issues"

# Step 1: Fix ownership of shared host directory to 1000:1000
student_exec \
  --step-name "Fix ownership of shared directory to 1000:1000" \
  --cmd "chown 1000:1000 \$HOME/rl-labs/perm-issue/shared" \
  --expect-exit-code 0

# Step 2: Run container as --user 1000:1000 to write /shared/status.txt
student_exec \
  --step-name "Write /shared/status.txt from container" \
  --cmd "docker run --rm --user 1000:1000 -v \$HOME/rl-labs/perm-issue/shared:/shared alpine:3.18.5 sh -c 'echo perm-fixed-ok > /shared/status.txt'" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bind-mount ownership fixed and container wrote status.txt."
