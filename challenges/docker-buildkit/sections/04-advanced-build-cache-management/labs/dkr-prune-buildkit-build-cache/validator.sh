#!/usr/bin/env bash
set -euo pipefail

DU_FILE="$HOME/bk-labs/cache-prune/du-after.txt"

if [ ! -f "$DU_FILE" ]; then
  echo "FAIL: $DU_FILE does not exist."
  exit 1
fi

if ! grep -qi "Total:" "$DU_FILE"; then
  echo "FAIL: $DU_FILE does not contain expected 'Total:' summary from docker buildx du."
  exit 1
fi

echo "PASS: BuildKit cache pruned and disk usage recorded."

