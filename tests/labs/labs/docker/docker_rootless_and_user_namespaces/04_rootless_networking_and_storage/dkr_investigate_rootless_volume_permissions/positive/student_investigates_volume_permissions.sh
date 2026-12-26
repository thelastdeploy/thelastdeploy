#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Rootless Volume Permissions
# Module: docker-rootless-and-user-namespaces
# Section: 04-rootless-networking-and-storage
# Lab ID: dkr-investigate-rootless-volume-permissions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-rootless-volume-permissions"

# Step 1: Run container with --user 1000:1000 writing to bind-mounted directory
student_exec \
  --step-name "Write owner-test.txt as --user 1000:1000" \
  --cmd "docker run --rm --user 1000:1000 -v \$HOME/rl-labs/vol-perms/data:/data alpine:3.18.5 sh -c 'echo uid-mapped-ok > /data/owner-test.txt'" \
  --expect-exit-code 0

# Step 2: Verify host file ownership is 1000:1000
student_exec \
  --step-name "Verify host file ownership is 1000:1000" \
  --cmd "stat -c '%u:%g' \$HOME/rl-labs/vol-perms/data/owner-test.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1000:1000"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bind-mounted file created with 1000:1000 ownership."
