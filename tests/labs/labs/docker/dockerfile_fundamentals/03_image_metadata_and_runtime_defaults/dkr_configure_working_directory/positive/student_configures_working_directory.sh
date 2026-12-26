#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Working Directory
# Module: dockerfile-fundamentals
# Section: 03-image-metadata-and-runtime-defaults
# Lab ID: dkr-configure-working-directory
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-working-directory"

# Step 1: Inspect workspace directory
student_exec \
  --step-name "Check $HOME/df-labs/workdir workspace" \
  --cmd "ls -la \"\$HOME/df-labs/workdir\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with WORKDIR and build df-workdir:1.0
student_exec \
  --step-name "Write Dockerfile with WORKDIR /usr/src/app" \
  --cmd "printf 'FROM alpine:3.18.5\nWORKDIR /usr/src/app\nCMD [\"pwd\"]\n' > \"\$HOME/df-labs/workdir/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-workdir:1.0" \
  --cmd "docker build -t df-workdir:1.0 \"\$HOME/df-labs/workdir\"" \
  --expect-exit-code 0

# Step 3: Self-verify working directory
student_exec \
  --step-name "Run df-workdir:1.0 to verify pwd" \
  --cmd "docker run --rm df-workdir:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/usr/src/app"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: WORKDIR configured and verified."
