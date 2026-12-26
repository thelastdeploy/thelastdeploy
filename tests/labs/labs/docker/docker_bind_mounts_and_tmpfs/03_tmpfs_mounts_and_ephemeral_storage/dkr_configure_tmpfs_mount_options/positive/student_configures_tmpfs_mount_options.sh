#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Tmpfs Mount Options
# Module: docker-bind-mounts-and-tmpfs
# Section: 03-tmpfs-mounts-and-ephemeral-storage
# Lab ID: dkr-configure-tmpfs-mount-options
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-tmpfs-mount-options"

# Step 1: Run bm-tmpfs-opts with 64m tmpfs size limit
student_exec \
  --step-name "Start bm-tmpfs-opts with 64m tmpfs mount at /mnt/ram" \
  --cmd "docker run -d --name bm-tmpfs-opts --mount type=tmpfs,destination=/mnt/ram,tmpfs-size=67108864 alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 2: Self-verify 64 MB tmpfs size inside container
student_exec \
  --step-name "Verify /mnt/ram is 64 MB tmpfs" \
  --cmd "docker exec bm-tmpfs-opts df -Pm /mnt/ram" \
  --expect-exit-code 0 \
  --expect-stdout-contains "64"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: tmpfs mount configured with 64m size limit."

