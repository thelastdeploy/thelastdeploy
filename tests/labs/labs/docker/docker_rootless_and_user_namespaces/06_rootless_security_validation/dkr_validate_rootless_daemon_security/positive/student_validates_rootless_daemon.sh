#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Rootless Daemon Security
# Module: docker-rootless-and-user-namespaces
# Section: 06-rootless-security-validation
# Lab ID: dkr-validate-rootless-daemon-security
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-rootless-daemon-security"

# Step 1: Inspect daemon-posture.json with jq and record validation findings
student_exec \
  --step-name "Extract daemon posture fields to validation.txt" \
  --cmd "jq -r '\"rootless=\\(.rootless)\nsocket_mode=\\(.socket_mode)\ntcp_exposed=\\(.tcp_exposed)\"' \$HOME/rl-labs/val-daemon/daemon-posture.json > \$HOME/rl-labs/val-daemon/validation.txt" \
  --expect-exit-code 0

# Step 2: Verify validation.txt contents
student_exec \
  --step-name "Verify validation.txt contents" \
  --cmd "cat \$HOME/rl-labs/val-daemon/validation.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "rootless=true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Rootless daemon security posture validated."

