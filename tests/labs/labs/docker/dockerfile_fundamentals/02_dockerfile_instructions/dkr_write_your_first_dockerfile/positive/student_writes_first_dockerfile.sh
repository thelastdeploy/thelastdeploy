#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Writes First Dockerfile
# Module: dockerfile-fundamentals
# Section: 02-dockerfile-instructions
# Lab ID: dkr-write-your-first-dockerfile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-write-your-first-dockerfile"

# Step 1: Inspect workspace directory
student_exec \
  --step-name "Check $HOME/df-labs/first workspace" \
  --cmd "ls -la \"\$HOME/df-labs/first\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile and build df-first:1.0
student_exec \
  --step-name "Write Dockerfile in $HOME/df-labs/first" \
  --cmd "printf 'FROM alpine:3.18.5\nCMD [\"echo\", \"hello-dockerfile\"]\n' > \"\$HOME/df-labs/first/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-first:1.0" \
  --cmd "docker build -t df-first:1.0 \"\$HOME/df-labs/first\"" \
  --expect-exit-code 0

# Step 3: Self-verify by running container
student_exec \
  --step-name "Run df-first:1.0 container" \
  --cmd "docker run --rm df-first:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "hello-dockerfile"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: First Dockerfile built and verified."

