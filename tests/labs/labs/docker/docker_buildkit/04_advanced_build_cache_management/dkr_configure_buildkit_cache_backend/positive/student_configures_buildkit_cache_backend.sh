#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures BuildKit Cache Backend
# Module: docker-buildkit
# Section: 04-advanced-build-cache-management
# Lab ID: dkr-configure-buildkit-cache-backend
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-buildkit-cache-backend"

# Step 1: Create and activate docker-container builder
student_exec \
  --step-name "Create and activate docker-container builder bk-max-builder" \
  --cmd "docker buildx create --name bk-max-builder --driver docker-container --use" \
  --expect-exit-code 0

# Step 2: Build bk-cache-max:1.0 with mode=max local cache export
student_exec \
  --step-name "Build bk-cache-max:1.0 with mode=max local cache export" \
  --cmd "cd \"\$HOME/bk-labs/cache-backend\" && docker buildx build --cache-to type=local,dest=./cache-max,mode=max --load -t bk-cache-max:1.0 ." \
  --expect-exit-code 0

# Step 3: Self-verify cache-max/index.json and blobs exist
student_exec \
  --step-name "Verify cache-max/index.json and blobs directory" \
  --cmd "ls -la \"\$HOME/bk-labs/cache-backend/cache-max/index.json\" \"\$HOME/bk-labs/cache-backend/cache-max/blobs\"" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit local cache backend configured with mode=max."
