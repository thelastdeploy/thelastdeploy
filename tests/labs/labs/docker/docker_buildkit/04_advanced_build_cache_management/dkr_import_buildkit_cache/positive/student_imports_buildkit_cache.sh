#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Imports BuildKit Cache
# Module: docker-buildkit
# Section: 04-advanced-build-cache-management
# Lab ID: dkr-import-buildkit-cache
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-import-buildkit-cache"

# Step 1: Build bk-cache-imp:1.0 importing cache from ./bk-cache and capturing import.log
student_exec \
  --step-name "Build bk-cache-imp:1.0 importing local cache and saving import.log" \
  --cmd "cd \"\$HOME/bk-labs/cache-import\" && docker buildx build --cache-from type=local,src=./bk-cache --progress=plain --load -t bk-cache-imp:1.0 . > import.log 2>&1" \
  --expect-exit-code 0

# Step 2: Self-verify import.log shows cache import or CACHED steps
student_exec \
  --step-name "Verify import.log shows cache usage" \
  --cmd "cat \"\$HOME/bk-labs/cache-import/import.log\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "importing cache manifest"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit cache imported and verified"
