#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Image Layer Structures
# Module: dockerfile-fundamentals
# Section: 04-docker-image-layers-and-build-behavior
# Lab ID: dkr-compare-image-layer-structures
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-image-layer-structures"

# Step 1: Inspect both images
student_exec \
  --step-name "Inspect layer counts of df-cmp-multi:1.0 and df-cmp-single:1.0" \
  --cmd "docker image inspect df-cmp-multi:1.0 --format '{{len .RootFS.Layers}}' && docker image inspect df-cmp-single:1.0 --format '{{len .RootFS.Layers}}'" \
  --expect-exit-code 0

# Step 2: Save comparison to layer_compare.txt
student_exec \
  --step-name "Write layer_compare.txt" \
  --cmd "mkdir -p \"\$HOME/df-labs\" && printf 'multi=%s\nsingle=%s\n' \"\$(docker image inspect df-cmp-multi:1.0 --format '{{len .RootFS.Layers}}')\" \"\$(docker image inspect df-cmp-single:1.0 --format '{{len .RootFS.Layers}}')\" > \"\$HOME/df-labs/layer_compare.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify layer_compare.txt
student_exec \
  --step-name "Verify layer_compare.txt contents" \
  --cmd "cat \"\$HOME/df-labs/layer_compare.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "multi="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-layer vs single-layer image comparison verified."
