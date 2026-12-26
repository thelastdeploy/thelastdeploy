#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Prunes BuildKit Build Cache
# Module: docker-buildkit
# Section: 04-advanced-build-cache-management
# Lab ID: dkr-prune-buildkit-build-cache
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-prune-buildkit-build-cache"

# Step 1: Inspect BuildKit cache usage before pruning
student_exec \
  --step-name "Inspect BuildKit cache usage with docker buildx du" \
  --cmd "docker buildx du" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Total:"

# Step 2: Prune unused BuildKit cache and record post-prune du output
student_exec \
  --step-name "Prune BuildKit cache and save docker buildx du to du-after.txt" \
  --cmd "docker buildx prune -f && docker buildx du > \"\$HOME/bk-labs/cache-prune/du-after.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify du-after.txt
student_exec \
  --step-name "Verify du-after.txt contains Total:" \
  --cmd "cat \"\$HOME/bk-labs/cache-prune/du-after.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Total:"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit cache pruned and disk usage recorded."
