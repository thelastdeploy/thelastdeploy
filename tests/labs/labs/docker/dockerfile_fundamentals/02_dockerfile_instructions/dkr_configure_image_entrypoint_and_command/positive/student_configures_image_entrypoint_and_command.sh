#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Image ENTRYPOINT and CMD
# Module: dockerfile-fundamentals
# Section: 02-dockerfile-instructions
# Lab ID: dkr-configure-image-entrypoint-and-command
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-image-entrypoint-and-command"

# Step 1: Inspect workspace directory
student_exec \
  --step-name "Check $HOME/df-labs/entry workspace" \
  --cmd "ls -la \"\$HOME/df-labs/entry\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with ENTRYPOINT and CMD and build df-entry:1.0
student_exec \
  --step-name "Write Dockerfile with ENTRYPOINT and CMD" \
  --cmd "printf 'FROM alpine:3.18.5\nENTRYPOINT [\"echo\"]\nCMD [\"default-msg\"]\n' > \"\$HOME/df-labs/entry/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-entry:1.0" \
  --cmd "docker build -t df-entry:1.0 \"\$HOME/df-labs/entry\"" \
  --expect-exit-code 0

# Step 3: Self-verify default and overridden CMD arguments
student_exec \
  --step-name "Test default CMD output" \
  --cmd "docker run --rm df-entry:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "default-msg"

student_exec \
  --step-name "Test overridden CMD output" \
  --cmd "docker run --rm df-entry:1.0 custom-msg" \
  --expect-exit-code 0 \
  --expect-stdout-contains "custom-msg"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: ENTRYPOINT and CMD behavior verified."

