#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 01-inspecting-container-configuration / dkr-inspect-container-configuration
set -euo pipefail

FILE="$HOME/insp-labs/cfg_info.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

IMG=$(grep -E '^image=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
PORT=$(grep -E '^app_port=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
OWNER=$(grep -E '^owner=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$IMG" != "alpine:3.18.5" ] || [ "$PORT" != "8080" ] || [ "$OWNER" != "sre" ]; then
  echo "FAIL: Expected image=alpine:3.18.5, app_port=8080, owner=sre in $FILE."
  exit 1
fi

echo "PASS: Container configuration inspected accurately."
exit 0

