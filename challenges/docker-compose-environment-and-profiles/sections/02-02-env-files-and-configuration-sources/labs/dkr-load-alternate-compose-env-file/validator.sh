#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 02-env-files-and-configuration-sources / dkr-load-alternate-compose-env-file
set -euo pipefail

REND="$HOME/ce-labs/alt_rendered.json"

if [ ! -f "$REND" ] || ! jq empty "$REND" >/dev/null 2>&1; then
  echo "FAIL: $REND missing or invalid JSON."
  exit 1
fi

IMG=$(jq -r '.services.web.image // empty' "$REND")
AE=$(jq -r '.services.web.environment.APP_ENV // empty' "$REND")

if [ "$IMG" != "alpine:3.18.5" ] || [ "$AE" != "qa" ]; then
  echo "FAIL: Expected image='alpine:3.18.5' and APP_ENV='qa', got image='$IMG' APP_ENV='$AE'."
  exit 1
fi

echo "PASS: Alternate --env-file loaded and rendered."
exit 0

