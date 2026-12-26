#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Build Cache Behavior
# Module: docker-build-contexts-and-cache
# Section: 05-build-cache-optimization-and-debugging
# Lab ID: dkr-investigate-build-cache-behavior
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-build-cache-behavior"

# Step 1: Inspect Dockerfile with ARG CACHE_BUST
student_exec \
  --step-name "Inspect $HOME/bc-labs/investigate/Dockerfile" \
  --cmd "cat \"\$HOME/bc-labs/investigate/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "CACHE_BUST"

# Step 2: Build bc-bust:1.0 (default) and bc-bust:2.0 (CACHE_BUST=2)
student_exec \
  --step-name "Build bc-bust:1.0 and bc-bust:2.0" \
  --cmd "docker build -t bc-bust:1.0 \"\$HOME/bc-labs/investigate\" && docker build --build-arg CACHE_BUST=2 -t bc-bust:2.0 \"\$HOME/bc-labs/investigate\"" \
  --expect-exit-code 0

# Step 3: Record /s1.txt from both images into bust_result.txt
student_exec \
  --step-name "Save /s1.txt outputs to bust_result.txt" \
  --cmd "printf 'v1=%s\nv2=%s\n' \"\$(docker run --rm bc-bust:1.0 cat /s1.txt)\" \"\$(docker run --rm bc-bust:2.0 cat /s1.txt)\" > \"\$HOME/bc-labs/bust_result.txt\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Verify bust_result.txt contents" \
  --cmd "cat \"\$HOME/bc-labs/bust_result.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v2=step1-2"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Build cache invalidation via ARG verified."

