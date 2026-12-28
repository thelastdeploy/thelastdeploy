#!/bin/bash
# validator.sh — docker-compose-storage / 03-volume-naming-and-lifecycle / dkr-inspect-compose-volume-project-scoping
set -euo pipefail

FILE="$HOME/cs-labs/scope_vol.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

VN=$(grep -E '^volume_name=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
PL=$(grep -E '^project_label=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$VN" != "cs-scope_cache-vol" ] || [ "$PL" != "cs-scope" ]; then
  echo "FAIL: Expected volume_name=cs-scope_cache-vol and project_label=cs-scope in $FILE."
  exit 1
fi

echo "PASS: Project-scoped volume naming inspected."
exit 0

