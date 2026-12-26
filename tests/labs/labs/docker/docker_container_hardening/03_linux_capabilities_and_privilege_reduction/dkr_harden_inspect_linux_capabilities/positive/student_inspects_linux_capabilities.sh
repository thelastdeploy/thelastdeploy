#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Linux Capabilities
# Module: docker-container-hardening
# Section: 03-linux-capabilities-and-privilege-reduction
# Lab ID: dkr-harden-inspect-linux-capabilities
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-harden-inspect-linux-capabilities"

# Step 1: Inspect CapEff and CapBnd inside hrd-cap-target
student_exec \
  --step-name "Save CapEff and CapBnd to cap-status.txt" \
  --cmd "docker exec hrd-cap-target grep -E '^(CapEff|CapBnd):' /proc/self/status > \$HOME/hrd-labs/caps/cap-status.txt" \
  --expect-exit-code 0

# Step 2: Verify cap-status.txt contents
student_exec \
  --step-name "Verify cap-status.txt contents" \
  --cmd "cat \$HOME/hrd-labs/caps/cap-status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "CapEff:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container capability bitmasks inspected."

