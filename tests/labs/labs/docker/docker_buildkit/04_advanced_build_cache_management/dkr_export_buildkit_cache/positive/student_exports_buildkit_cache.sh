#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Exports BuildKit Cache
# Module: docker-buildkit
# Section: 04-advanced-build-cache-management
# Lab ID: dkr-export-buildkit-cache
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-export-buildkit-cache"

# Step 1: Ensure a docker-container builder is active
student_exec \
  --step-name "Create and activate docker-container builder bk-cache-builder" \
  --cmd "docker buildx create --name bk-cache-builder --driver docker-container --use" \
  --expect-exit-code 0

# Step 2: Build bk-cache-exp:1.0 (--load) and export local cache to ./bk-cache
student_exec \
  --step-name "Build bk-cache-exp:1.0 and export local BuildKit cache" \
  --cmd "cd \"\$HOME/bk-labs/cache-export\" && docker buildx build --cache-to type=local,dest=./bk-cache --load -t bk-cache-exp:1.0 ." \
  --expect-exit-code 0

# Step 3: Self-verify ./bk-cache/index.json exists
student_exec \
  --step-name "Verify bk-cache/index.json exists" \
  --cmd "ls -la \"\$HOME/bk-labs/cache-export/bk-cache/index.json\"" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit cache exported"
