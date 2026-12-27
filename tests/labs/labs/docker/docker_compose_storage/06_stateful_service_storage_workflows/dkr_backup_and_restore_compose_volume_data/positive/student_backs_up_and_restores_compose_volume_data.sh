#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Backs Up and Restores Compose Volume Data
# Module: docker-compose-storage
# Section: 06-stateful-service-storage-workflows
# Lab ID: dkr-backup-and-restore-compose-volume-data
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-backup-and-restore-compose-volume-data"

# Step 1: Back up cs-bkp_src-data into $HOME/cs-labs/compose_backup.tar.gz
student_exec \
  --step-name "Back up cs-bkp_src-data to compose_backup.tar.gz" \
  --cmd "docker run --rm -v cs-bkp_src-data:/data:ro -v \"\$HOME/cs-labs:/backup\" alpine:3.18.5 tar -czf /backup/compose_backup.tar.gz -C /data ." \
  --expect-exit-code 0

# Step 2: Create cs-restored-vol and restore archive into it
student_exec \
  --step-name "Create cs-restored-vol and restore compose_backup.tar.gz" \
  --cmd "docker volume create cs-restored-vol && docker run --rm -v cs-restored-vol:/data -v \"\$HOME/cs-labs:/backup:ro\" alpine:3.18.5 tar -xzf /backup/compose_backup.tar.gz -C /data" \
  --expect-exit-code 0

# Step 3: Verify restored records.csv
student_exec \
  --step-name "Verify records.csv in cs-restored-vol" \
  --cmd "docker run --rm -v cs-restored-vol:/data alpine:3.18.5 cat /data/records.csv" \
  --expect-exit-code 0 \
  --expect-stdout-contains "id,name"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose volume backed up and restored."

