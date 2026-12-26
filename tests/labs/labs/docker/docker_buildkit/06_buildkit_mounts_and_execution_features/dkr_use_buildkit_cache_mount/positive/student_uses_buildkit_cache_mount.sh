#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses BuildKit Cache Mount
# Module: docker-buildkit
# Section: 06-buildkit-mounts-and-execution-features
# Lab ID: dkr-use-buildkit-cache-mount
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-buildkit-cache-mount"

# Step 1: Update Dockerfile with RUN --mount=type=cache,target=/var/cache/bkdemo
student_exec \
  --step-name "Update \$HOME/bk-labs/cache-mount/Dockerfile with cache mount" \
  --cmd "cat <<'EOF' > \"\$HOME/bk-labs/cache-mount/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
ARG CACHE_BUST=1
RUN --mount=type=cache,target=/var/cache/bkdemo sh -c 'echo hit >> /var/cache/bkdemo/hits.log && wc -l < /var/cache/bkdemo/hits.log > /etc/cache-hits'
EOF" \
  --expect-exit-code 0

# Step 2: Build bk-cache-mount:1.0 twice with distinct CACHE_BUST args to exercise cache mount persistence
student_exec \
  --step-name "Build bk-cache-mount:1.0 twice with cache mount" \
  --cmd "cd \"\$HOME/bk-labs/cache-mount\" && docker build --build-arg CACHE_BUST=1 -t bk-cache-mount:1.0 . && docker build --build-arg CACHE_BUST=2 -t bk-cache-mount:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /etc/cache-hits >= 2 and hits.log is absent from image
student_exec \
  --step-name "Verify /etc/cache-hits in bk-cache-mount:1.0" \
  --cmd "docker run --rm bk-cache-mount:1.0 sh -c 'cat /etc/cache-hits && ! test -e /var/cache/bkdemo/hits.log'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "2"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit cache mount persisted across builds without bloating the image."
