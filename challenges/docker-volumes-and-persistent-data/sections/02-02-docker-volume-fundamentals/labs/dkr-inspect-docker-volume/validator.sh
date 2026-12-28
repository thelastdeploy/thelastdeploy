#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 02-docker-volume-fundamentals / dkr-inspect-docker-volume
set -euo pipefail

FILE="$HOME/vol-labs/volume_info.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_DRV=$(docker volume inspect vol-inspect-target --format '{{.Driver}}')
EXP_MNT=$(docker volume inspect vol-inspect-target --format '{{.Mountpoint}}')

ACT_DRV=$(grep -E '^driver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_MNT=$(grep -E '^mountpoint=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_DRV" != "$EXP_DRV" ]; then
  echo "FAIL: Expected driver='$EXP_DRV', got '${ACT_DRV:-<missing>}'."
  exit 1
fi

if [ "$ACT_MNT" != "$EXP_MNT" ]; then
  echo "FAIL: Expected mountpoint='$EXP_MNT', got '${ACT_MNT:-<missing>}'."
  exit 1
fi

echo "PASS: Volume driver and mountpoint verified."
exit 0

