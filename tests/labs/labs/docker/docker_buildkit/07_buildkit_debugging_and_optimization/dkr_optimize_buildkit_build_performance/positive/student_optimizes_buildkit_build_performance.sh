#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Optimizes BuildKit Build Performance
# Module: docker-buildkit
# Section: 07-buildkit-debugging-and-optimization
# Lab ID: dkr-optimize-buildkit-build-performance
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-optimize-buildkit-build-performance"

# Step 1: Reorder Dockerfile so stable RUN with cache mount precedes COPY app.txt
student_exec \
  --step-name "Optimize \$HOME/bk-labs/optimize-bk/Dockerfile" \
  --cmd "cat <<'EOF' > \"\$HOME/bk-labs/optimize-bk/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=cache,target=/var/cache/pkg echo \"deps-ready\" > /etc/deps-ready
COPY app.txt /app/app.txt
EOF" \
  --expect-exit-code 0

# Step 2: Build initial bk-optimized:1.0, update app.txt to v2, and rebuild saving rebuild.log
student_exec \
  --step-name "Build bk-optimized:1.0, update app.txt to v2, and rebuild with rebuild.log" \
  --cmd "cd \"\$HOME/bk-labs/optimize-bk\" && docker build -t bk-optimized:1.0 . && echo v2 > app.txt && docker build --progress=plain -t bk-optimized:1.0 . > rebuild.log 2>&1" \
  --expect-exit-code 0

# Step 3: Verify rebuild.log shows CACHED and /app/app.txt is v2
student_exec \
  --step-name "Verify CACHED in rebuild.log and v2 in image" \
  --cmd "grep CACHED \"\$HOME/bk-labs/optimize-bk/rebuild.log\" && docker run --rm bk-optimized:1.0 cat /app/app.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v2"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit Dockerfile optimized with instruction ordering and cache mount."
