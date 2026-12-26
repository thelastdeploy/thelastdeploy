#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Fixes Inefficient Dockerfile
# Module: dockerfile-fundamentals
# Section: 06-dockerfile-best-practices
# Lab ID: dkr-fix-inefficient-dockerfile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-fix-inefficient-dockerfile"

# Step 1: Inspect initial multi-RUN Dockerfile
student_exec \
  --step-name "Inspect initial Dockerfile in $HOME/df-labs/fix" \
  --cmd "cat \"\$HOME/df-labs/fix/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/opt/build/d"

# Step 2: Consolidate into a single RUN instruction and build df-optimized:1.0
student_exec \
  --step-name "Consolidate RUN instructions and build df-optimized:1.0" \
  --cmd "printf 'FROM alpine:3.18.5\nRUN mkdir -p /opt/build && touch /opt/build/a /opt/build/b /opt/build/c /opt/build/d\n' > \"\$HOME/df-labs/fix/Dockerfile\" && docker build -t df-optimized:1.0 \"\$HOME/df-labs/fix\"" \
  --expect-exit-code 0

# Step 3: Self-verify layer count and files
student_exec \
  --step-name "Verify layer count and /opt/build files" \
  --cmd "docker image inspect df-optimized:1.0 --format '{{len .RootFS.Layers}}' && docker run --rm df-optimized:1.0 ls /opt/build" \
  --expect-exit-code 0 \
  --expect-stdout-contains "d"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Consolidated RUN instructions into a single layer."

