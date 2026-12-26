#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Single-Stage and Multi-Stage Images
# Module: docker-multi-stage-builds
# Section: 03-build-and-runtime-separation
# Lab ID: dkr-compare-single-stage-and-multi-stage-images
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-single-stage-and-multi-stage-images"

# Step 1: Build both msb-single:1.0 and msb-multi:1.0
student_exec \
  --step-name "Build msb-single:1.0 and msb-multi:1.0" \
  --cmd "cd \"\$HOME/msb-labs/compare-size\" && docker build -f Dockerfile.single -t msb-single:1.0 . && docker build -f Dockerfile.multi -t msb-multi:1.0 ." \
  --expect-exit-code 0

# Step 2: Inspect byte sizes and write size-report.txt
student_exec \
  --step-name "Record single and multi image byte sizes to size-report.txt" \
  --cmd "cd \"\$HOME/msb-labs/compare-size\" && printf 'single=%s\nmulti=%s\n' \"\$(docker image inspect --format '{{.Size}}' msb-single:1.0)\" \"\$(docker image inspect --format '{{.Size}}' msb-multi:1.0)\" > size-report.txt" \
  --expect-exit-code 0

# Step 3: Self-verify size-report.txt
student_exec \
  --step-name "Verify size-report.txt contents" \
  --cmd "cat \"\$HOME/msb-labs/compare-size/size-report.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "multi="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Single-stage"
