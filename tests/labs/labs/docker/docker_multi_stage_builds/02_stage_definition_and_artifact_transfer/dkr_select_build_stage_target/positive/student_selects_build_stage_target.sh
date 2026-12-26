#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Selects Build Stage Target
# Module: docker-multi-stage-builds
# Section: 02-stage-definition-and-artifact-transfer
# Lab ID: dkr-select-build-stage-target
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-select-build-stage-target"

# Step 1: Build only the tester stage with --target tester
student_exec \
  --step-name "Build tester stage with --target tester as msb-tester:1.0" \
  --cmd "cd \"\$HOME/msb-labs/target-stage\" && docker build --target tester -t msb-tester:1.0 ." \
  --expect-exit-code 0

# Step 2: Verify /etc/test-result exists and /etc/prod-marker is absent
student_exec \
  --step-name "Verify /etc/test-result and absence of /etc/prod-marker" \
  --cmd "docker run --rm msb-tester:1.0 sh -c 'cat /etc/test-result && ! test -e /etc/prod-marker'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "tests-passed"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Targeted stage 'tester' built as msb-tester:1.0."
