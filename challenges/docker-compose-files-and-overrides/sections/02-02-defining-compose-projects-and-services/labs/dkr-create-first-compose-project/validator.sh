#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 02-defining-compose-projects-and-services / dkr-create-first-compose-project
set -euo pipefail

FILE="$HOME/cmp-labs/first/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

if grep -qE '^version:' "$FILE"; then
  echo "FAIL: Remove obsolete 'version:' field from $FILE."
  exit 1
fi

if ! docker compose -f "$FILE" ps --services --filter status=running | grep -qx 'web'; then
  echo "FAIL: Service 'web' is not running in $FILE."
  exit 1
fi

if ! curl -sf http://localhost:8090 >/dev/null; then
  echo "FAIL: http://localhost:8090 is not responding."
  exit 1
fi

echo "PASS: First Compose project created and running."
exit 0

