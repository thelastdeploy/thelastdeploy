#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects BuildKit Build Progress Output
# Module: docker-buildkit
# Section: 03-buildkit-build-frontend-and-syntax
# Lab ID: dkr-inspect-buildkit-build-progress-output
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-buildkit-build-progress-output"

# Step 1: Build bk-progress:1.0 with --no-cache and --progress=plain, saving plain-build.log
student_exec \
  --step-name "Build bk-progress:1.0 with --no-cache --progress=plain and save plain-build.log" \
  --cmd "cd \"\$HOME/bk-labs/progress-out\" && docker build --no-cache --progress=plain -t bk-progress:1.0 . > plain-build.log 2>&1" \
  --expect-exit-code 0

# Step 2: Self-verify plain-build.log contains PROGRESS_STEP_OUTPUT
student_exec \
  --step-name "Verify PROGRESS_STEP_OUTPUT in plain-build.log" \
  --cmd "grep 'PROGRESS_STEP_OUTPUT' \"\$HOME/bk-labs/progress-out/plain-build.log\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PROGRESS_STEP_OUTPUT"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit plain progress output captured cleanly."
