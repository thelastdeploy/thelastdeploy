#!/bin/bash
# validator.sh — docker-compose-development-workflows / 02-source-code-mounting-and-live-reload / dkr-configure-development-file-watch
set -euo pipefail

FILE="$HOME/cdw-labs/watch/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

CFG=$(docker compose -f "$FILE" config --format json)
ACT=$(echo "$CFG" | jq -r '.services.app.develop.watch[0].action // empty')
TGT=$(echo "$CFG" | jq -r '.services.app.develop.watch[0].target // empty')

if [ "$ACT" != "sync+restart" ] || [ "$TGT" != "/app/src" ]; then
  echo "FAIL: Expected develop.watch action='sync+restart' and target='/app/src', got action='$ACT' target='$TGT'."
  exit 1
fi

echo "PASS: Compose develop.watch sync+restart configured."
exit 0

