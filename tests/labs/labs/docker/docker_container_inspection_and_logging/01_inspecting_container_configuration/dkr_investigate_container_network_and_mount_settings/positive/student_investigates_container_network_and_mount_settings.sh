#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Network and Mount Settings
# Module: docker-container-inspection-and-logging
# Section: 01-inspecting-container-configuration
# Lab ID: dkr-investigate-container-network-and-mount-settings
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-network-and-mount-settings"

# Step 1: Inspect NetworkSettings and Mounts on insp-net-app
student_exec \
  --step-name "Inspect insp-net-app networks and mounts" \
  --cmd "docker inspect insp-net-app --format '{{json .NetworkSettings.Networks}}' | jq . && docker inspect insp-net-app --format '{{json .Mounts}}' | jq ." \
  --expect-exit-code 0 \
  --expect-stdout-contains "insp-net"

# Step 2: Save network, ip, and mount_dest to net_mount.txt
student_exec \
  --step-name "Write net_mount.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && IP=\$(docker inspect insp-net-app --format '{{(index .NetworkSettings.Networks \"insp-net\").IPAddress}}') && MNT=\$(docker inspect insp-net-app --format '{{(index .Mounts 0).Destination}}') && printf 'network=insp-net\nip=%s\nmount_dest=%s\n' \"\$IP\" \"\$MNT\" > \"\$HOME/insp-labs/net_mount.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify net_mount.txt
student_exec \
  --step-name "Verify net_mount.txt contents" \
  --cmd "cat \"\$HOME/insp-labs/net_mount.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mount_dest=/data"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container network and mount settings verified."

