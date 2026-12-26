#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Backs Up Volume Data
# Module: docker-volumes-and-persistent-data
# Section: 04-volume-management-and-maintenance
# Lab ID: dkr-backup-volume-data
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-backup-volume-data"

# Step 1: Inspect source volume contents
student_exec \
  --step-name "List files in vol-backup-src" \
  --cmd "docker run --rm -v vol-backup-src:/data:ro alpine:3.18.5 ls -la /data" \
  --expect-exit-code 0 \
  --expect-stdout-contains "config.yaml"

# Step 2: Archive vol-backup-src into $HOME/vol-labs/backup.tar.gz
student_exec \
  --step-name "Back up vol-backup-src to backup.tar.gz" \
  --cmd "docker run --rm -v vol-backup-src:/data:ro -v \"\$HOME/vol-labs:/backup\" alpine:3.18.5 tar -czf /backup/backup.tar.gz -C /data ." \
  --expect-exit-code 0

# Step 3: Self-verify archive contents
student_exec \
  --step-name "List contents of backup.tar.gz" \
  --cmd "tar -tzf \"\$HOME/vol-labs/backup.tar.gz\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "state.db"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume data archived into backup.tar.gz."

