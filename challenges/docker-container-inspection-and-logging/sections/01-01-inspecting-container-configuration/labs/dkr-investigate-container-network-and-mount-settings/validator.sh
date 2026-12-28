#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 01-inspecting-container-configuration / dkr-investigate-container-network-and-mount-settings
set -euo pipefail

FILE="$HOME/insp-labs/net_mount.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_IP=$(docker inspect insp-net-app --format '{{(index .NetworkSettings.Networks "insp-net").IPAddress}}')

ACT_NET=$(grep -E '^network=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_IP=$(grep -E '^ip=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_MNT=$(grep -E '^mount_dest=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_NET" != "insp-net" ] || [ "$ACT_IP" != "$EXP_IP" ] || [ "$ACT_MNT" != "/data" ]; then
  echo "FAIL: Expected network=insp-net, ip=$EXP_IP, mount_dest=/data in $FILE."
  exit 1
fi

echo "PASS: Container network and mount settings verified."
exit 0

