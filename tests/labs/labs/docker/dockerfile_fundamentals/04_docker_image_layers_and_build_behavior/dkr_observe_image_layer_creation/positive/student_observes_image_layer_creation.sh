#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Observes Image Layer Creation
# Module: dockerfile-fundamentals
# Section: 04-docker-image-layers-and-build-behavior
# Lab ID: dkr-observe-image-layer-creation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-observe-image-layer-creation"

# Step 1: Inspect workspace
student_exec \
  --step-name "Check $HOME/df-labs/observe workspace" \
  --cmd "ls -la \"\$HOME/df-labs/observe\"" \
  --expect-exit-code 0

# Step 2: Write Dockerfile with two RUN instructions and build df-observe:1.0
student_exec \
  --step-name "Write Dockerfile with two separate RUN instructions" \
  --cmd "printf 'FROM alpine:3.18.5\nRUN echo \"step1\" > /step1.txt\nRUN echo \"step2\" > /step2.txt\n' > \"\$HOME/df-labs/observe/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build df-observe:1.0 and record layer count" \
  --cmd "docker build -t df-observe:1.0 \"\$HOME/df-labs/observe\" && docker image inspect df-observe:1.0 --format '{{len .RootFS.Layers}}' > \"\$HOME/df-labs/observe_layers.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify observe_layers.txt
student_exec \
  --step-name "Verify observe_layers.txt" \
  --cmd "cat \"\$HOME/df-labs/observe_layers.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "3"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Two new RUN layers created and observed."
