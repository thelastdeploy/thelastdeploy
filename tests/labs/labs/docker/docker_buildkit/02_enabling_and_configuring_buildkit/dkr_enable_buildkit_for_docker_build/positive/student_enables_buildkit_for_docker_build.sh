#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Enables BuildKit for Docker Build
# Module: docker-buildkit
# Section: 02-enabling-and-configuring-buildkit
# Lab ID: dkr-enable-buildkit-for-docker-build
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-enable-buildkit-for-docker-build"

# Step 1: Build bk-hello:1.0 with DOCKER_BUILDKIT=1 and --progress=plain, saving build.log
student_exec \
  --step-name "Build bk-hello:1.0 with DOCKER_BUILDKIT=1 and save build.log" \
  --cmd "cd \"\$HOME/bk-labs/enable-bk\" && DOCKER_BUILDKIT=1 docker build --progress=plain -t bk-hello:1.0 . > build.log 2>&1" \
  --expect-exit-code 0

# Step 2: Self-verify build.log contains BuildKit output
student_exec \
  --step-name "Verify build.log contains BuildKit step output" \
  --cmd "grep 'load build definition' \"\$HOME/bk-labs/enable-bk/build.log\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "load build definition"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image bk-hello:1.0 built with BuildKit and build log captured."
