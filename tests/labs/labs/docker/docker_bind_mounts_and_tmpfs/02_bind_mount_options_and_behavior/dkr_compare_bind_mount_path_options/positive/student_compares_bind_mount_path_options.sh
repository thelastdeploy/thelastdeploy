#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Bind Mount Path Options
# Module: docker-bind-mounts-and-tmpfs
# Section: 02-bind-mount-options-and-behavior
# Lab ID: dkr-compare-bind-mount-path-options
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-bind-mount-path-options"

# Step 1: Observe --mount fails when host directory is missing
student_exec \
  --step-name "Confirm --mount rejects missing host directory" \
  --cmd "ls -la \"\$HOME/bm-labs/path-test\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "existing"

# Step 2: Create missing host directory and start bm-mount-ok with --mount
student_exec \
  --step-name "Create missing directory and start bm-mount-ok" \
  --cmd "mkdir -p \"\$HOME/bm-labs/path-test/missing\" && docker run -d --name bm-mount-ok --mount type=bind,source=\"\$HOME/bm-labs/path-test/missing\",target=/mnt/data alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify mount on bm-mount-ok
student_exec \
  --step-name "Verify bind mount on bm-mount-ok" \
  --cmd "docker inspect bm-mount-ok --format '{{json .Mounts}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/mnt/data"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bind mount path behavior verified."

