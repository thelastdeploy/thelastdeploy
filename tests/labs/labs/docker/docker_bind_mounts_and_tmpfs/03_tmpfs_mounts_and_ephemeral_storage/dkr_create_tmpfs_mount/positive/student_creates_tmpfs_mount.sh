#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Tmpfs Mount
# Module: docker-bind-mounts-and-tmpfs
# Section: 03-tmpfs-mounts-and-ephemeral-storage
# Lab ID: dkr-create-tmpfs-mount
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-tmpfs-mount"

# Step 1: Run bm-tmpfs-app with a tmpfs mount at /tmp/cache
student_exec \
  --step-name "Start bm-tmpfs-app with tmpfs mount at /tmp/cache" \
  --cmd "docker run -d --name bm-tmpfs-app --mount type=tmpfs,destination=/tmp/cache alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 2: Self-verify /tmp/cache is mounted as tmpfs inside container
student_exec \
  --step-name "Verify /tmp/cache filesystem type is tmpfs" \
  --cmd "docker exec bm-tmpfs-app df -T /tmp/cache" \
  --expect-exit-code 0 \
  --expect-stdout-contains "tmpfs"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: tmpfs mount created at /tmp/cache."

