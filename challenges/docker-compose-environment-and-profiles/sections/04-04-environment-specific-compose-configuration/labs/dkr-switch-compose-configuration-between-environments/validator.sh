#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 04-environment-specific-compose-configuration / dkr-switch-compose-configuration-between-environments
set -euo pipefail

DEV_J="$HOME/ce-labs/switch_dev.json"
STG_J="$HOME/ce-labs/switch_staging.json"

if [ ! -f "$DEV_J" ] || [ ! -f "$STG_J" ]; then
  echo "FAIL: Missing switch_dev.json or switch_staging.json."
  exit 1
fi

DEV_M=$(jq -r '.services.app.environment.ENV_MODE // empty' "$DEV_J")
STG_M=$(jq -r '.services.app.environment.ENV_MODE // empty' "$STG_J")

if [ "$DEV_M" != "dev" ] || [ "$STG_M" != "staging" ]; then
  echo "FAIL: Expected ENV_MODE='dev' in switch_dev.json and 'staging' in switch_staging.json."
  exit 1
fi

echo "PASS: Switched Compose configuration cleanly between environments."
exit 0

