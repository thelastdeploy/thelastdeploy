#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Persists Container Data with Volumes
# Module: docker-volumes-and-persistent-data
# Section: 03-mounting-volumes-into-containers
# Lab ID: dkr-persist-container-data-with-volumes
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-persist-container-data-with-volumes"

# Step 1: Verify vol-persist-db exists
student_exec \
  --step-name "Inspect vol-persist-db volume" \
  --cmd "docker volume inspect vol-persist-db --format '{{.Name}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "vol-persist-db"

# Step 2: Write record=101 from a temporary container and remove it
student_exec \
  --step-name "Write /data/db.txt via temporary container" \
  --cmd "docker run --rm -v vol-persist-db:/data alpine:3.18.5 sh -c 'echo \"record=101\" > /data/db.txt'" \
  --expect-exit-code 0

# Step 3: Start vol-persist-reader mounting vol-persist-db and verify /data/db.txt
student_exec \
  --step-name "Start vol-persist-reader with vol-persist-db" \
  --cmd "docker run -d --name vol-persist-reader -v vol-persist-db:/data alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

student_exec \
  --step-name "Verify /data/db.txt inside vol-persist-reader" \
  --cmd "docker exec vol-persist-reader cat /data/db.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "record=101"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container data persisted across container replacement."

