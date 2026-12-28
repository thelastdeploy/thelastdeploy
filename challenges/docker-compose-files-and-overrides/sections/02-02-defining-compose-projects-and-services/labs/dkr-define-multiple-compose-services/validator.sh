#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 02-defining-compose-projects-and-services / dkr-define-multiple-compose-services
set -euo pipefail

FILE="$HOME/cmp-labs/multi/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

RUNNING=$(docker compose -f "$FILE" ps --services --filter status=running)
for svc in web worker; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running."
    exit 1
  fi
done

echo "PASS: Multiple Compose services defined and running."
exit 0

