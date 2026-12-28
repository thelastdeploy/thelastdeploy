#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 02-defining-compose-projects-and-services / dkr-organize-compose-project-structure
set -euo pipefail

FILE="$HOME/cmp-labs/org/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

PNAME=$(docker compose -f "$FILE" config --format json | jq -r '.name // empty')
if [ "$PNAME" != "cmp-org-app" ]; then
  echo "FAIL: Expected top-level project name 'cmp-org-app', got '${PNAME:-<missing>}'."
  exit 1
fi

RUNNING=$(docker compose -f "$FILE" ps --services --filter status=running)
for svc in api proxy; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running."
    exit 1
  fi
done

echo "PASS: Compose project structure and top-level name verified."
exit 0

