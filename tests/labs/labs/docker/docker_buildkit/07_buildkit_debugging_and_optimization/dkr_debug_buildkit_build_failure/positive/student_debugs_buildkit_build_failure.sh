#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs BuildKit Build Failure
# Module: docker-buildkit
# Section: 07-buildkit-debugging-and-optimization
# Lab ID: dkr-debug-buildkit-build-failure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-buildkit-build-failure"

# Step 1: Attempt build with --progress=plain to diagnose failure
student_exec \
  --step-name "Run failing build with --progress=plain to diagnose root cause" \
  --cmd "cd \"\$HOME/bk-labs/debug-fail\" && docker build --progress=plain -t bk-debug-fixed:1.0 . 2>&1 || true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app.conf"

# Step 2: Fix .dockerignore so app.conf is included and rebuild bk-debug-fixed:1.0
student_exec \
  --step-name "Fix .dockerignore and build bk-debug-fixed:1.0" \
  --cmd "cd \"\$HOME/bk-labs/debug-fail\" && : > .dockerignore && docker build -t bk-debug-fixed:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /etc/app.conf inside built image
student_exec \
  --step-name "Verify /etc/app.conf inside bk-debug-fixed:1.0" \
  --cmd "docker run --rm bk-debug-fixed:1.0 cat /etc/app.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app-config=prod"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit build failure diagnosed and fixed."
