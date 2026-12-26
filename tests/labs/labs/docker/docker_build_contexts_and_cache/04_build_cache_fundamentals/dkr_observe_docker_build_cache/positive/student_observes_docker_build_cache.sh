#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Observes Docker Build Cache
# Module: docker-build-contexts-and-cache
# Section: 04-build-cache-fundamentals
# Lab ID: dkr-observe-docker-build-cache
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-observe-docker-build-cache"

# Step 1: Inspect Dockerfile in cache-obs and run initial build
student_exec \
  --step-name "Inspect $HOME/bc-labs/cache-obs Dockerfile" \
  --cmd "cat \"\$HOME/bc-labs/cache-obs/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "COPY data.txt"

student_exec \
  --step-name "Run initial build for bc-cache:1.0" \
  --cmd "docker build -t bc-cache:1.0 \"\$HOME/bc-labs/cache-obs\"" \
  --expect-exit-code 0

# Step 2: Run second build with --progress=plain and log output
student_exec \
  --step-name "Rebuild bc-cache:1.0 and save build cache log" \
  --cmd "docker build -t bc-cache:1.0 \"\$HOME/bc-labs/cache-obs\" > \"\$HOME/bc-labs/cached_build.log\" 2>&1" \
  --expect-exit-code 0

# Step 3: Self-verify CACHED steps in log
student_exec \
  --step-name "Verify CACHED marker in cached_build.log" \
  --cmd "grep -iE 'CACHED|Using cache' \"\$HOME/bc-labs/cached_build.log\"" \
  --expect-exit-code 0

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Build cache hits observed and logged."

