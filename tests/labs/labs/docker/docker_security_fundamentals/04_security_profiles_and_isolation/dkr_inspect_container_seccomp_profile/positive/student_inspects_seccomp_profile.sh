#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Seccomp Profile
# Module: docker-security-fundamentals
# Section: 04-security-profiles-and-isolation
# Lab ID: dkr-inspect-container-seccomp-profile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-seccomp-profile"

# Step 1: Compare Seccomp mode between default and seccomp=unconfined containers
student_exec \
  --step-name "Compare default and unconfined Seccomp modes" \
  --cmd "docker run --rm alpine:3.18.5 grep '^Seccomp:' /proc/self/status > \$HOME/sec-labs/seccomp-inspect/seccomp-compare.txt && docker run --rm --security-opt seccomp=unconfined alpine:3.18.5 grep '^Seccomp:' /proc/self/status >> \$HOME/sec-labs/seccomp-inspect/seccomp-compare.txt" \
  --expect-exit-code 0

# Step 2: Verify seccomp-compare.txt contents
student_exec \
  --step-name "Verify seccomp-compare.txt contents" \
  --cmd "cat \$HOME/sec-labs/seccomp-inspect/seccomp-compare.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Seccomp:"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Seccomp filter modes inspected and compared."

