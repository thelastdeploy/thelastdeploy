#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reuses Volume Across Containers
# Module: docker-volumes-and-persistent-data
# Section: 03-mounting-volumes-into-containers
# Lab ID: dkr-reuse-volume-across-containers
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-reuse-volume-across-containers"

# Step 1: Create vol-shared and start vol-writer
student_exec \
  --step-name "Create vol-shared volume" \
  --cmd "docker volume create vol-shared" \
  --expect-exit-code 0

student_exec \
  --step-name "Start vol-writer and write /shared/msg.txt" \
  --cmd "docker run -d --name vol-writer -v vol-shared:/shared alpine:3.18.5 sleep 1000 && docker exec vol-writer sh -c 'echo \"shared-ok\" > /shared/msg.txt'" \
  --expect-exit-code 0

# Step 2: Start vol-reader with read-only mount
student_exec \
  --step-name "Start vol-reader with read-only mount of vol-shared" \
  --cmd "docker run -d --name vol-reader -v vol-shared:/shared:ro alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify vol-reader can read /shared/msg.txt
student_exec \
  --step-name "Verify vol-reader reads /shared/msg.txt" \
  --cmd "docker exec vol-reader cat /shared/msg.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "shared-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume shared between writer and read-only reader containers."

