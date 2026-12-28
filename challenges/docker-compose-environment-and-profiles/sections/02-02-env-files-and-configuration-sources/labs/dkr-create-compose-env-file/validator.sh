#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 02-env-files-and-configuration-sources / dkr-create-compose-env-file
set -euo pipefail

ENV_F="$HOME/ce-labs/dotenv/.env"
REND="$HOME/ce-labs/dotenv_rendered.json"

if [ ! -f "$ENV_F" ]; then
  echo "FAIL: $ENV_F not found."
  exit 1
fi

if [ ! -f "$REND" ] || ! jq empty "$REND" >/dev/null 2>&1; then
  echo "FAIL: $REND missing or invalid JSON."
  exit 1
fi

IMG=$(jq -r '.services.web.image // empty' "$REND")
AE=$(jq -r '.services.web.environment.APP_ENV // empty' "$REND")

if [ "$IMG" != "alpine:3.18.5" ] || [ "$AE" != "staging" ]; then
  echo "FAIL: Expected image='alpine:3.18.5' and APP_ENV='staging', got image='$IMG' APP_ENV='$AE'."
  exit 1
fi

echo "PASS: .env file created and interpolated."
exit 0

