#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses BuildKit Tmpfs Mount
# Module: docker-buildkit
# Section: 06-buildkit-mounts-and-execution-features
# Lab ID: dkr-use-buildkit-tmpfs-mount
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-buildkit-tmpfs-mount"

# Step 1: Update Dockerfile with RUN --mount=type=tmpfs
student_exec \
  --step-name "Update \$HOME/bk-labs/tmpfs-mount/Dockerfile with tmpfs mount" \
  --cmd "cat <<'EOF' > \"\$HOME/bk-labs/tmpfs-mount/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=tmpfs,target=/tmp/scratch sh -c 'echo scratch-data > /tmp/scratch/temp.dat && echo tmpfs-ok > /etc/tmpfs-done'
EOF" \
  --expect-exit-code 0

# Step 2: Build bk-tmpfs-mount:1.0
student_exec \
  --step-name "Build bk-tmpfs-mount:1.0 image" \
  --cmd "cd \"\$HOME/bk-labs/tmpfs-mount\" && docker build -t bk-tmpfs-mount:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /etc/tmpfs-done and absence of /tmp/scratch/temp.dat
student_exec \
  --step-name "Verify /etc/tmpfs-done and absence of /tmp/scratch/temp.dat" \
  --cmd "docker run --rm bk-tmpfs-mount:1.0 sh -c 'cat /etc/tmpfs-done && ! test -e /tmp/scratch/temp.dat'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "tmpfs-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit tmpfs mount isolated ephemeral scratch data."
