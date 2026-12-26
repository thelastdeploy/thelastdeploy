#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Controls Build Context File Inclusion
# Module: docker-build-contexts-and-cache
# Section: 02-local-build-contexts-and-file-inclusion
# Lab ID: dkr-control-build-context-file-inclusion
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-control-build-context-file-inclusion"

# Step 1: Inspect initial Dockerfile and directory layout
student_exec \
  --step-name "Inspect $HOME/bc-labs/scope layout and Dockerfile" \
  --cmd "ls -la \"\$HOME/bc-labs/scope\" && cat \"\$HOME/bc-labs/scope/docker/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "COPY . ."

# Step 2: Scope Dockerfile to COPY src/ ./src/ and build with -f docker/Dockerfile
student_exec \
  --step-name "Update docker/Dockerfile to copy only src/" \
  --cmd "printf 'FROM alpine:3.18.5\nWORKDIR /app\nCOPY src/ ./src/\n' > \"\$HOME/bc-labs/scope/docker/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build bc-scoped:1.0 from $HOME/bc-labs/scope using -f docker/Dockerfile" \
  --cmd "docker build -f \"\$HOME/bc-labs/scope/docker/Dockerfile\" -t bc-scoped:1.0 \"\$HOME/bc-labs/scope\"" \
  --expect-exit-code 0

# Step 3: Self-verify /app contents in bc-scoped:1.0
student_exec \
  --step-name "Verify only /app/src/index.txt is present" \
  --cmd "docker run --rm bc-scoped:1.0 find /app -type f" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/app/src/index.txt"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Build context file inclusion scoped to src/."

