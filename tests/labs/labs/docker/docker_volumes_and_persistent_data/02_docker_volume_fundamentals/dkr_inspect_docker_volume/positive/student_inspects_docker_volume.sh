#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Docker Volume
# Module: docker-volumes-and-persistent-data
# Section: 02-docker-volume-fundamentals
# Lab ID: dkr-inspect-docker-volume
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-docker-volume"

# Step 1: Inspect vol-inspect-target
student_exec \
  --step-name "Inspect vol-inspect-target driver and mountpoint" \
  --cmd "docker volume inspect vol-inspect-target --format 'driver={{.Driver}} mountpoint={{.Mountpoint}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "driver="

# Step 2: Save driver and mountpoint to volume_info.txt
student_exec \
  --step-name "Write volume_info.txt" \
  --cmd "mkdir -p \"\$HOME/vol-labs\" && printf 'driver=%s\nmountpoint=%s\n' \"\$(docker volume inspect vol-inspect-target --format '{{.Driver}}')\" \"\$(docker volume inspect vol-inspect-target --format '{{.Mountpoint}}')\" > \"\$HOME/vol-labs/volume_info.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify volume_info.txt
student_exec \
  --step-name "Verify volume_info.txt contents" \
  --cmd "cat \"\$HOME/vol-labs/volume_info.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mountpoint="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Volume driver and mountpoint verified."

