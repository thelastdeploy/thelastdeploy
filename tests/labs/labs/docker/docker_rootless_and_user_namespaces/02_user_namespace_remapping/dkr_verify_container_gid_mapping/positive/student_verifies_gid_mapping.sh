#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Verifies Container GID Mapping
# Module: docker-rootless-and-user-namespaces
# Section: 02-user-namespace-remapping
# Lab ID: dkr-verify-container-gid-mapping
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-verify-container-gid-mapping"

# Step 1: Run alpine container to inspect /proc/self/gid_map
student_exec \
  --step-name "Save container /proc/self/gid_map to gid-check.txt" \
  --cmd "docker run --rm alpine:3.18.5 cat /proc/self/gid_map > \$HOME/rl-labs/gid-map/gid-check.txt" \
  --expect-exit-code 0

# Step 2: Verify gid-check.txt is non-empty
student_exec \
  --step-name "Verify gid-check.txt contents" \
  --cmd "cat \$HOME/rl-labs/gid-map/gid-check.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "0"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container /proc/self/gid_map inspected and saved."
