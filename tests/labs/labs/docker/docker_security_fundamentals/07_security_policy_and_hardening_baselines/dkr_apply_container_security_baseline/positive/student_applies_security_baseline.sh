#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Applies Container Security Baseline
# Module: docker-security-fundamentals
# Section: 07-security-policy-and-hardening-baselines
# Lab ID: dkr-apply-container-security-baseline
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-apply-container-security-baseline"

# Step 1: Launch sec-baseline-app with all security baseline controls
student_exec \
  --step-name "Run sec-baseline-app with full security baseline" \
  --cmd "docker run -d --name sec-baseline-app --user 10001:10001 --read-only --tmpfs /tmp:rw,noexec,nosuid --cap-drop=ALL --security-opt no-new-privileges:true --pids-limit=64 alpine:3.18.5 sleep infinity" \
  --expect-exit-code 0

# Step 2: Inspect sec-baseline-app security settings
student_exec \
  --step-name "Verify sec-baseline-app user and readonly rootfs" \
  --cmd "docker inspect --format '{{.Config.User}} {{.HostConfig.ReadonlyRootfs}}' sec-baseline-app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "10001:10001 true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container security baseline applied cleanly to 'sec-baseline-app'."
