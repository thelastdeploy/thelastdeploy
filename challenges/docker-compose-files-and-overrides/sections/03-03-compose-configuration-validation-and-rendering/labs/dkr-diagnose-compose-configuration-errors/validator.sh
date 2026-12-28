#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 03-compose-configuration-validation-and-rendering / dkr-diagnose-compose-configuration-errors
set -euo pipefail

FILE="$HOME/cmp-labs/broken/compose.yaml"

if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

if ! docker compose -f "$FILE" config --quiet >/dev/null 2>&1; then
  echo "FAIL: $FILE still fails 'docker compose config --quiet'."
  exit 1
fi

IMG=$(docker compose -f "$FILE" config --format json | jq -r '.services.web.image // empty')
if [ "$IMG" != "nginx:alpine" ]; then
  echo "FAIL: Expected services.web.image='nginx:alpine', got '${IMG:-<missing>}'."
  exit 1
fi

echo "PASS: Compose configuration error diagnosed and fixed."
exit 0

