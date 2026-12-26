#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Optimizes Dockerfile Layer Cache
# Module: docker-build-contexts-and-cache
# Section: 05-build-cache-optimization-and-debugging
# Lab ID: dkr-optimize-dockerfile-layer-cache
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-optimize-dockerfile-layer-cache"

# Step 1: Inspect initial Dockerfile and src directory
student_exec \
  --step-name "Inspect $HOME/bc-labs/opt/Dockerfile and src/" \
  --cmd "cat \"\$HOME/bc-labs/opt/Dockerfile\" && ls -la \"\$HOME/bc-labs/opt/src\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "scratch.tmp"

# Step 2: Add *.tmp to .dockerignore, reorder RUN before COPY, and build bc-opt:1.0
student_exec \
  --step-name "Create .dockerignore excluding *.tmp recursively" \
  --cmd "printf '*.tmp\n**/*.tmp\n' > \"\$HOME/bc-labs/opt/.dockerignore\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Reorder RUN before COPY and build bc-opt:1.0" \
  --cmd "printf 'FROM alpine:3.18.5\nRUN mkdir -p /opt/deps && echo installed > /opt/deps/manifest.txt\nCOPY src/ /app/src/\n' > \"\$HOME/bc-labs/opt/Dockerfile\" && docker build -t bc-opt:1.0 \"\$HOME/bc-labs/opt\"" \
  --expect-exit-code 0

# Step 3: Self-verify /app/src contents
student_exec \
  --step-name "Verify main.txt is present and scratch.tmp is excluded" \
  --cmd "docker run --rm bc-opt:1.0 ls -la /app/src" \
  --expect-exit-code 0 \
  --expect-stdout-contains "main.txt"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Dockerfile layer cache and .dockerignore optimized."

