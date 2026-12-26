#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Read-Only Bind Mount
# Module: docker-bind-mounts-and-tmpfs
# Section: 02-bind-mount-options-and-behavior
# Lab ID: dkr-configure-read-only-bind-mount
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-read-only-bind-mount"

# Step 1: Inspect seeded app.conf on host
student_exec \
  --step-name "Inspect $HOME/bm-labs/ro-cfg/app.conf" \
  --cmd "cat \"\$HOME/bm-labs/ro-cfg/app.conf\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "env=prod"

# Step 2: Run bm-ro-app with read-only bind mount
student_exec \
  --step-name "Start bm-ro-app with read-only bind mount at /etc/app" \
  --cmd "docker run -d --name bm-ro-app -v \"\$HOME/bm-labs/ro-cfg:/etc/app:ro\" alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify read-only mount and file visibility
student_exec \
  --step-name "Verify RW=false and /etc/app/app.conf inside bm-ro-app" \
  --cmd "docker inspect bm-ro-app --format '{{json .Mounts}}' && docker exec bm-ro-app cat /etc/app/app.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains '"RW":false'

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Read-only bind mount configured and verified."

