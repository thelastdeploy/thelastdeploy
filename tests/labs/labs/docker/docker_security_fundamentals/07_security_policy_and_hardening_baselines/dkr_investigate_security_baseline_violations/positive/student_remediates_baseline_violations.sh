#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Security Baseline Violations
# Module: docker-security-fundamentals
# Section: 07-security-policy-and-hardening-baselines
# Lab ID: dkr-investigate-security-baseline-violations
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-security-baseline-violations"

# Step 1: Recreate sec-violator with full security baseline controls
student_exec \
  --step-name "Recreate sec-violator with hardened baseline flags" \
  --cmd "docker rm -f sec-violator && docker run -d --name sec-violator --user 10001:10001 --read-only --cap-drop=ALL --security-opt no-new-privileges:true alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Verify Seccomp mode is 2 (filtered)
student_exec \
  --step-name "Verify Seccomp mode is 2 inside sec-violator" \
  --cmd "docker exec sec-violator grep '^Seccomp:' /proc/self/status" \
  --expect-exit-code 0 \
  --expect-stdout-contains "2"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Security baseline violations remediated on 'sec-violator'."
