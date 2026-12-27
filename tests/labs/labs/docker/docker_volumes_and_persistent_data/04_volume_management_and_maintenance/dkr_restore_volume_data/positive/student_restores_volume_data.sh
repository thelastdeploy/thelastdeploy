#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Restores Volume Data
# Module: docker-volumes-and-persistent-data
# Section: 04-volume-management-and-maintenance
# Lab ID: dkr-restore-volume-data
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-restore-volume-data"

# Step 1: Inspect seeded backup archive
student_exec \
  --step-name "Inspect seed-backup.tar.gz contents" \
  --cmd "tar -tzf \"\$HOME/vol-labs/seed-backup.tar.gz\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app.dat"

# Step 2: Create vol-restore-dst and extract archive into it
student_exec \
  --step-name "Create vol-restore-dst and restore seed-backup.tar.gz" \
  --cmd "docker volume create vol-restore-dst && docker run --rm -v vol-restore-dst:/data -v \"\$HOME/vol-labs:/backup:ro\" alpine:3.18.5 tar -xzf /backup/seed-backup.tar.gz -C /data" \
  --expect-exit-code 0

# Step 3: Self-verify restored app.dat inside vol-restore-dst
student_exec \
  --step-name "Verify /data/app.dat inside vol-restore-dst" \
  --cmd "docker run --rm -v vol-restore-dst:/data:ro alpine:3.18.5 cat /data/app.dat" \
  --expect-exit-code 0 \
  --expect-stdout-contains "restored-data"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Archive restored into vol-restore-dst."

