#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Adds Image Metadata with Labels
# Module: dockerfile-fundamentals
# Section: 03-image-metadata-and-runtime-defaults
# Lab ID: dkr-add-image-metadata-with-labels
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-add-image-metadata-with-labels"

# Step 1: Inspect workspace directory
student_exec \
  --step-name "Check $HOME/df-labs/labels workspace" \
  --cmd "ls -la \"\$HOME/df-labs/labels\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with LABEL instructions and build df-labels:1.0
student_exec \
  --step-name "Write Dockerfile with LABEL metadata" \
  --cmd "printf 'FROM alpine:3.18.5\nLABEL maintainer=\"platform-team\" version=\"1.0\"\n' > \"\$HOME/df-labs/labels/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-labels:1.0" \
  --cmd "docker build -t df-labels:1.0 \"\$HOME/df-labs/labels\"" \
  --expect-exit-code 0

# Step 3: Self-verify image labels
student_exec \
  --step-name "Inspect Labels on df-labels:1.0" \
  --cmd "docker image inspect df-labels:1.0 --format '{{json .Config.Labels}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "platform-team"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image LABEL metadata verified."
