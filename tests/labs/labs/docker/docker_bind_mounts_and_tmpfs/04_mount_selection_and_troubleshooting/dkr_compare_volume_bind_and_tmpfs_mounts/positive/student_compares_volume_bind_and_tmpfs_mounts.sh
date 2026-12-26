#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Volume, Bind, and Tmpfs Mounts
# Module: docker-bind-mounts-and-tmpfs
# Section: 04-mount-selection-and-troubleshooting
# Lab ID: dkr-compare-volume-bind-and-tmpfs-mounts
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-volume-bind-and-tmpfs-mounts"

# Step 1: Create named volume and verify host config file
student_exec \
  --step-name "Create bm-named-vol and check multi-cfg/cfg.txt" \
  --cmd "docker volume create bm-named-vol && cat \"\$HOME/bm-labs/multi-cfg/cfg.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mode=multi"

# Step 2: Run bm-multi-mount with volume, read-only bind mount, and tmpfs mount
student_exec \
  --step-name "Start bm-multi-mount with all three mount types" \
  --cmd "docker run -d --name bm-multi-mount -v bm-named-vol:/var/lib/data -v \"\$HOME/bm-labs/multi-cfg:/etc/cfg:ro\" --tmpfs /tmp/scratch alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify mounts on bm-multi-mount
student_exec \
  --step-name "Verify mounts on bm-multi-mount" \
  --cmd "docker inspect bm-multi-mount --format '{{json .Mounts}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "bm-named-vol"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume, read-only bind mount, and tmpfs mount combined on one container."

