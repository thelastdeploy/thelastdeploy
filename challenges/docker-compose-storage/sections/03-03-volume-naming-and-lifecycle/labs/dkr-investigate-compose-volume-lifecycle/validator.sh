#!/bin/bash
# validator.sh — docker-compose-storage / 03-volume-naming-and-lifecycle / dkr-investigate-compose-volume-lifecycle
set -euo pipefail

FILE="$HOME/cs-labs/lifecycle.txt"

if docker volume inspect cs-life_tmp-vol >/dev/null 2>&1; then
  echo "FAIL: Managed volume 'cs-life_tmp-vol' still exists (run 'docker compose down -v')."
  exit 1
fi

if ! docker volume inspect cs-life-ext-keep >/dev/null 2>&1; then
  echo "FAIL: External volume 'cs-life-ext-keep' should still exist."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

D_M=$(grep -E '^down_removes_managed=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
DV_M=$(grep -E '^down_v_removes_managed=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
DV_E=$(grep -E '^down_v_removes_external=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$D_M" != "no" ] || [ "$DV_M" != "yes" ] || [ "$DV_E" != "no" ]; then
  echo "FAIL: Expected down_removes_managed=no, down_v_removes_managed=yes, down_v_removes_external=no in $FILE."
  exit 1
fi

echo "PASS: Compose volume lifecycle behavior verified."
exit 0

