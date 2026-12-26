#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Resolves Bind Mount Permission Issues
# Module: docker-bind-mounts-and-tmpfs
# Section: 04-mount-selection-and-troubleshooting
# Lab ID: dkr-resolve-bind-mount-permission-issues
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-resolve-bind-mount-permission-issues"

# Step 1: Inspect host directory ownership
student_exec \
  --step-name "Inspect $HOME/bm-labs/perm-host permissions" \
  --cmd "ls -ld \"\$HOME/bm-labs/perm-host\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "root"

# Step 2: Update ownership to 1000:1000 and write /app/out/result.txt from bm-perm-app
student_exec \
  --step-name "Change ownership of $HOME/bm-labs/perm-host to 1000:1000" \
  --cmd "sudo chown 1000:1000 \"\$HOME/bm-labs/perm-host\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Write bind-ok to /app/out/result.txt inside bm-perm-app" \
  --cmd "docker exec bm-perm-app sh -c 'echo \"bind-ok\" > /app/out/result.txt'" \
  --expect-exit-code 0

# Step 3: Self-verify result.txt on host
student_exec \
  --step-name "Verify $HOME/bm-labs/perm-host/result.txt" \
  --cmd "cat \"\$HOME/bm-labs/perm-host/result.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "bind-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bind mount permission issue resolved."

