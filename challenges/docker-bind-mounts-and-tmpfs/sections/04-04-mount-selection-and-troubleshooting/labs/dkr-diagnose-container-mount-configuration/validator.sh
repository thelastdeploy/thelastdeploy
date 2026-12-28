#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 04-mount-selection-and-troubleshooting / dkr-diagnose-container-mount-configuration
set -euo pipefail

FILE="$HOME/bm-labs/diag_mounts.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

D_VAL=$(grep -E '^data=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
H_VAL=$(grep -E '^host=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
E_VAL=$(grep -E '^ephem=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$D_VAL" != "volume" ] || [ "$H_VAL" != "bind" ] || [ "$E_VAL" != "tmpfs" ]; then
  echo "FAIL: Expected data=volume, host=bind, ephem=tmpfs in $FILE."
  exit 1
fi

echo "PASS: Container mount configuration diagnosed accurately."
exit 0

