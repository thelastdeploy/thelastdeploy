#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 07-compose-configuration-maintenance / dkr-investigate-compose-file-compatibility
set -euo pipefail

FILE="$HOME/cmp-labs/compat_report.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

PREF=$(grep -E '^preferred_file=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
VER=$(grep -E '^version_field_required=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$PREF" != "compose.yaml" ] || [ "$VER" != "no" ]; then
  echo "FAIL: Expected preferred_file=compose.yaml and version_field_required=no in $FILE."
  exit 1
fi

echo "PASS: Compose file compatibility and precedence verified."
exit 0

