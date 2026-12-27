#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses RUN in Dockerfile
# Module: dockerfile-fundamentals
# Section: 02-dockerfile-instructions
# Lab ID: dkr-use-run-in-dockerfile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-run-in-dockerfile"

# Step 1: Inspect workspace directory
student_exec \
  --step-name "Check $HOME/df-labs/run workspace" \
  --cmd "ls -la \"\$HOME/df-labs/run\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with RUN instruction and build df-run:1.0
student_exec \
  --step-name "Write Dockerfile with RUN instruction" \
  --cmd "printf 'FROM alpine:3.18.5\nRUN mkdir -p /opt/app && echo \"ready\" > /opt/app/status.txt\n' > \"\$HOME/df-labs/run/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-run:1.0" \
  --cmd "docker build -t df-run:1.0 \"\$HOME/df-labs/run\"" \
  --expect-exit-code 0

# Step 3: Self-verify /opt/app/status.txt inside built image
student_exec \
  --step-name "Verify /opt/app/status.txt in df-run:1.0" \
  --cmd "docker run --rm df-run:1.0 cat /opt/app/status.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ready"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: RUN instruction in Dockerfile verified."

