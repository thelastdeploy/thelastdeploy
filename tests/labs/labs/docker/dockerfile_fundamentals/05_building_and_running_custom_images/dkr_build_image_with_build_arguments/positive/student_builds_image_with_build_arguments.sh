#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Image with Build Arguments
# Module: dockerfile-fundamentals
# Section: 05-building-and-running-custom-images
# Lab ID: dkr-build-image-with-build-arguments
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-image-with-build-arguments"

# Step 1: Inspect workspace
student_exec \
  --step-name "Check $HOME/df-labs/buildargs workspace" \
  --cmd "ls -la \"\$HOME/df-labs/buildargs\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with ARG and ENV and build with --build-arg
student_exec \
  --step-name "Write Dockerfile with ARG APP_VERSION and ENV APP_VERSION" \
  --cmd "printf 'FROM alpine:3.18.5\nARG APP_VERSION=dev\nENV APP_VERSION=\$APP_VERSION\n' > \"\$HOME/df-labs/buildargs/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build df-args:2.1 with --build-arg APP_VERSION=2.1.0" \
  --cmd "docker build --build-arg APP_VERSION=2.1.0 -t df-args:2.1 \"\$HOME/df-labs/buildargs\"" \
  --expect-exit-code 0

# Step 3: Self-verify baked ENV in df-args:2.1
student_exec \
  --step-name "Inspect Config.Env of df-args:2.1" \
  --cmd "docker image inspect df-args:2.1 --format '{{.Config.Env}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "APP_VERSION=2.1.0"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Build argument ARG baked into image ENV."

