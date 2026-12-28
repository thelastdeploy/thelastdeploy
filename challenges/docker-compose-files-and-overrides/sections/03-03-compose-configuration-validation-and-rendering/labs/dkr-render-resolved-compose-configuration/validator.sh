#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 03-compose-configuration-validation-and-rendering / dkr-render-resolved-compose-configuration
set -euo pipefail

FILE="$HOME/cmp-labs/rendered.yaml"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! docker compose -f "$FILE" config --quiet >/dev/null 2>&1; then
  echo "FAIL: $FILE is not a valid rendered Compose file."
  exit 1
fi

RESTART=$(docker compose -f "$FILE" config --format json | jq -r '.services.api.restart // empty')
if [ "$RESTART" != "unless-stopped" ]; then
  echo "FAIL: Expected merged restart='unless-stopped' in $FILE, got '${RESTART:-<missing>}'."
  exit 1
fi

echo "PASS: Resolved Compose configuration rendered accurately."
exit 0

