#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reorders Build Instructions for Cache
# Module: docker-build-contexts-and-cache
# Section: 05-build-cache-optimization-and-debugging
# Lab ID: dkr-reorder-build-instructions-for-cache
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-reorder-build-instructions-for-cache"

# Step 1: Inspect initial Dockerfile
student_exec \
  --step-name "Inspect $HOME/bc-labs/reorder/Dockerfile" \
  --cmd "cat \"\$HOME/bc-labs/reorder/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "COPY app.txt"

# Step 2: Reorder both RUN instructions before COPY and build bc-reorder:1.0
student_exec \
  --step-name "Reorder RUN before COPY and build bc-reorder:1.0" \
  --cmd "printf 'FROM alpine:3.18.5\nRUN echo static-1 > /s1.txt\nRUN echo static-2 > /s2.txt\nCOPY app.txt /app/app.txt\n' > \"\$HOME/bc-labs/reorder/Dockerfile\" && docker build -t bc-reorder:1.0 \"\$HOME/bc-labs/reorder\"" \
  --expect-exit-code 0

# Step 3: Self-verify files inside bc-reorder:1.0
student_exec \
  --step-name "Verify /s1.txt, /s2.txt, and /app/app.txt" \
  --cmd "docker run --rm bc-reorder:1.0 sh -c 'cat /s1.txt /s2.txt /app/app.txt'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "static-1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Build instructions reordered for optimal caching."

