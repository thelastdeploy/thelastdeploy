#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Analyzes BuildKit Build Steps
# Module: docker-buildkit
# Section: 07-buildkit-debugging-and-optimization
# Lab ID: dkr-analyze-buildkit-build-steps
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-analyze-buildkit-build-steps"

# Step 1: Run cold build with --no-cache --progress=plain -> cold.log
student_exec \
  --step-name "Run cold build saving cold.log" \
  --cmd "cd \"\$HOME/bk-labs/analyze-steps\" && docker build --no-cache --progress=plain -t bk-analyze:1.0 . > cold.log 2>&1" \
  --expect-exit-code 0

# Step 2: Run warm build with --progress=plain -> warm.log
student_exec \
  --step-name "Run warm build saving warm.log" \
  --cmd "cd \"\$HOME/bk-labs/analyze-steps\" && docker build --progress=plain -t bk-analyze:1.0 . > warm.log 2>&1" \
  --expect-exit-code 0

# Step 3: Verify warm.log shows CACHED steps while cold.log does not
student_exec \
  --step-name "Verify CACHED appears in warm.log and not cold.log" \
  --cmd "cd \"\$HOME/bk-labs/analyze-steps\" && ! grep -q CACHED cold.log && grep CACHED warm.log" \
  --expect-exit-code 0 \
  --expect-stdout-contains "CACHED"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cold and warm BuildKit step logs captured and verified."
