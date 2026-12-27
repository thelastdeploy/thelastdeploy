#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Bind Mount
# Module: docker-bind-mounts-and-tmpfs
# Section: 01-bind-mount-fundamentals
# Lab ID: dkr-create-bind-mount
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-bind-mount"

# Step 1: Inspect seeded host directory
student_exec \
  --step-name "Inspect $HOME/bm-labs/basic/hello.txt on host" \
  --cmd "cat \"\$HOME/bm-labs/basic/hello.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "host-data"

# Step 2: Run bm-basic-app with bind mount
student_exec \
  --step-name "Start bm-basic-app bind-mounting $HOME/bm-labs/basic to /app/data" \
  --cmd "docker run -d --name bm-basic-app -v \"\$HOME/bm-labs/basic:/app/data\" alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify /app/data/hello.txt inside container
student_exec \
  --step-name "Verify /app/data/hello.txt inside bm-basic-app" \
  --cmd "docker exec bm-basic-app cat /app/data/hello.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "host-data"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bind mount created and verified."

