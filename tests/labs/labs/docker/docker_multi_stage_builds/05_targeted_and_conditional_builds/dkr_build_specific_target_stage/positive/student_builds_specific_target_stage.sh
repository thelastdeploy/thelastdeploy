#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Specific Target Stage
# Module: docker-multi-stage-builds
# Section: 05-targeted-and-conditional-builds
# Lab ID: dkr-build-specific-target-stage
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-specific-target-stage"

# Step 1: Build only the lint stage with --target lint
student_exec \
  --step-name "Build lint stage with --target lint as msb-lint:1.0" \
  --cmd "cd \"\$HOME/msb-labs/specific-target\" && docker build --target lint -t msb-lint:1.0 ." \
  --expect-exit-code 0

# Step 2: Verify /etc/lint-status exists and /etc/release-marker is absent
student_exec \
  --step-name "Verify /etc/lint-status and absence of /etc/release-marker" \
  --cmd "docker run --rm msb-lint:1.0 sh -c 'cat /etc/lint-status && ! test -e /etc/release-marker'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "lint-ok"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Specific target stage 'lint' built cleanly as msb-lint:1.0."

