#!/bin/bash
# validator.sh — docker-custom-network-drivers / 04-overlay-network-driver-fundamentals / dkr-inspect-overlay-network-requirements
set -euo pipefail

FILE="$HOME/drv-labs/overlay_req.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ST=$(grep -E '^local_state=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
REQ=$(grep -E '^swarm_required=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ST" != "inactive" ] || [ "$REQ" != "yes" ]; then
  echo "FAIL: Expected local_state=inactive and swarm_required=yes in $FILE."
  exit 1
fi

echo "PASS: Overlay network Swarm requirement verified."
exit 0

