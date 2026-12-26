#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Default Seccomp Profile
# Module: docker-container-hardening
# Section: 04-kernel-security-profiles
# Lab ID: dkr-inspect-default-seccomp-profile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-default-seccomp-profile"

# Step 1: Inspect default Seccomp mode inside alpine:3.18.5
student_exec \
  --step-name "Save Seccomp mode to seccomp.txt" \
  --cmd "docker run --rm alpine:3.18.5 grep '^Seccomp:' /proc/self/status > \$HOME/hrd-labs/seccomp-def/seccomp.txt" \
  --expect-exit-code 0

# Step 2: Verify seccomp.txt shows Seccomp: 2
student_exec \
  --step-name "Verify seccomp.txt contents" \
  --cmd "cat \$HOME/hrd-labs/seccomp-def/seccomp.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "2"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Default Seccomp BPF filter verified."

