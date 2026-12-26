#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Dockerfile Image Layers
# Module: dockerfile-fundamentals
# Section: 04-docker-image-layers-and-build-behavior
# Lab ID: dkr-inspect-dockerfile-image-layers
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-dockerfile-image-layers"

# Step 1: Inspect image history
student_exec \
  --step-name "Inspect df-layers-target:1.0 history" \
  --cmd "docker history df-layers-target:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "APP=demo"

# Step 2: Count RootFS.Layers and save to layer_count.txt
student_exec \
  --step-name "Save RootFS.Layers count to layer_count.txt" \
  --cmd "mkdir -p \"\$HOME/df-labs\" && docker image inspect df-layers-target:1.0 --format '{{len .RootFS.Layers}}' > \"\$HOME/df-labs/layer_count.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify layer_count.txt
student_exec \
  --step-name "Verify layer_count.txt" \
  --cmd "cat \"\$HOME/df-labs/layer_count.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "3"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image layer count verified."
