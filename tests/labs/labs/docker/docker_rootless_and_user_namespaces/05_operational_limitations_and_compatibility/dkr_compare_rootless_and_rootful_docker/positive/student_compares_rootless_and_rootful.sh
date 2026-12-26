#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Rootless and Rootful Docker
# Module: docker-rootless-and-user-namespaces
# Section: 05-operational-limitations-and-compatibility
# Lab ID: dkr-compare-rootless-and-rootful-docker
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-rootless-and-rootful-docker"

# Step 1: Inspect profiles.json
student_exec \
  --step-name "Inspect profiles.json" \
  --cmd "cat \$HOME/rl-labs/compare-modes/profiles.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "userns_remap"

# Step 2: Record classification to comparison-result.txt
student_exec \
  --step-name "Write comparison-result.txt" \
  --cmd "printf 'protects_against_daemon_compromise=profile_b\nrootful_with_userns_remap=profile_a\n' > \$HOME/rl-labs/compare-modes/comparison-result.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Rootless Docker and rootful userns-remap models compared accurately."
