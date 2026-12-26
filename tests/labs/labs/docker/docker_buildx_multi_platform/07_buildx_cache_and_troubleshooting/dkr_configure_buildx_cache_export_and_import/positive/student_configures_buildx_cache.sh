#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Buildx Cache Export and Import
# Module: docker-buildx-multi-platform
# Section: 07-buildx-cache-and-troubleshooting
# Lab ID: dkr-configure-buildx-cache-export-and-import
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-buildx-cache-export-and-import"

# Step 1: Build multi-platform image and export local Buildx cache
student_exec \
  --step-name "Build and export local Buildx cache" \
  --cmd "cd \$HOME/bx-labs/bx-cache && docker buildx build --platform linux/amd64,linux/arm64 --cache-to type=local,dest=./bx-cache,mode=max --output type=oci,dest=./out.tar ." \
  --expect-exit-code 0

# Step 2: Rebuild importing from local cache and save plain progress log
student_exec \
  --step-name "Rebuild importing cache and save warm-rebuild.log" \
  --cmd "cd \$HOME/bx-labs/bx-cache && docker buildx build --platform linux/amd64,linux/arm64 --cache-from type=local,src=./bx-cache --progress=plain --output type=oci,dest=./out2.tar . > warm-rebuild.log 2>&1" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-platform Buildx cache exported and imported."

