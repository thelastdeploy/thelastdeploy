#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Rebuilds Image After Cache Invalidation
# Module: docker-build-contexts-and-cache
# Section: 04-build-cache-fundamentals
# Lab ID: dkr-rebuild-image-after-cache-invalidation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-rebuild-image-after-cache-invalidation"

# Step 1: Inspect existing bc-rebuild:1.0 image ID
student_exec \
  --step-name "Inspect bc-rebuild:1.0 image ID" \
  --cmd "docker image inspect bc-rebuild:1.0 --format '{{.Id}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

# Step 2: Rebuild with --no-cache as bc-rebuild:1.1 and record both IDs
student_exec \
  --step-name "Rebuild bc-rebuild:1.1 with --no-cache" \
  --cmd "docker build --no-cache -t bc-rebuild:1.1 \"\$HOME/bc-labs/rebuild\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Save old_id and new_id to rebuild_ids.txt" \
  --cmd "printf 'old_id=%s\nnew_id=%s\n' \"\$(docker image inspect bc-rebuild:1.0 --format '{{.Id}}')\" \"\$(docker image inspect bc-rebuild:1.1 --format '{{.Id}}')\" > \"\$HOME/bc-labs/rebuild_ids.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify rebuild_ids.txt
student_exec \
  --step-name "Verify rebuild_ids.txt contents" \
  --cmd "cat \"\$HOME/bc-labs/rebuild_ids.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "new_id=sha256:"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image rebuilt cleanly with --no-cache."

