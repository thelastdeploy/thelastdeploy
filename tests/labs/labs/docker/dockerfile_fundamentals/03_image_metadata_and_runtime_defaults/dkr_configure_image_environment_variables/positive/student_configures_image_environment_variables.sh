#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Image Environment Variables
# Module: dockerfile-fundamentals
# Section: 03-image-metadata-and-runtime-defaults
# Lab ID: dkr-configure-image-environment-variables
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-image-environment-variables"

# Step 1: Inspect workspace directory
student_exec \
  --step-name "Check $HOME/df-labs/env workspace" \
  --cmd "ls -la \"\$HOME/df-labs/env\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with ENV instructions and build df-env:1.0
student_exec \
  --step-name "Write Dockerfile with ENV defaults" \
  --cmd "printf 'FROM alpine:3.18.5\nENV APP_MODE=production\nENV APP_PORT=9090\n' > \"\$HOME/df-labs/env/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-env:1.0" \
  --cmd "docker build -t df-env:1.0 \"\$HOME/df-labs/env\"" \
  --expect-exit-code 0

# Step 3: Self-verify ENV defaults in image
student_exec \
  --step-name "Verify APP_MODE and APP_PORT in df-env:1.0" \
  --cmd "docker image inspect df-env:1.0 --format '{{.Config.Env}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "APP_MODE=production"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image ENV defaults verified."
