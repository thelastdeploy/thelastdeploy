#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Observes Bind Mount File Synchronization
# Module: docker-bind-mounts-and-tmpfs
# Section: 01-bind-mount-fundamentals
# Lab ID: dkr-observe-bind-mount-file-synchronization
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-observe-bind-mount-file-synchronization"

# Step 1: Verify bm-sync-app mount
student_exec \
  --step-name "Inspect bm-sync-app bind mount" \
  --cmd "docker inspect bm-sync-app --format '{{json .Mounts}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/workspace"

# Step 2: Write from_host.txt on host and from_container.txt inside container
student_exec \
  --step-name "Write host-sync to from_host.txt on host" \
  --cmd "echo 'host-sync' > \"\$HOME/bm-labs/sync/from_host.txt\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Write container-sync to /workspace/from_container.txt inside bm-sync-app" \
  --cmd "docker exec bm-sync-app sh -c 'echo \"container-sync\" > /workspace/from_container.txt'" \
  --expect-exit-code 0

# Step 3: Self-verify both files across host and container
student_exec \
  --step-name "Verify two-way sync across host and container" \
  --cmd "docker exec bm-sync-app cat /workspace/from_host.txt && cat \"\$HOME/bm-labs/sync/from_container.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "container-sync"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Two-way bind mount synchronization verified."

