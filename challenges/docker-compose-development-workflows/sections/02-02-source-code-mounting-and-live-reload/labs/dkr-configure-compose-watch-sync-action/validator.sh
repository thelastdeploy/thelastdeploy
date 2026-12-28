#!/bin/bash
# validator.sh — docker-compose-development-workflows / 02-source-code-mounting-and-live-reload / dkr-configure-compose-watch-sync-action
set -euo pipefail

FILE="$HOME/cdw-labs/watch-sync/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

CFG=$(docker compose -f "$FILE" config --format json)
ACT=$(echo "$CFG" | jq -r '.services.web.develop.watch[0].action // empty')
TGT=$(echo "$CFG" | jq -r '.services.web.develop.watch[0].target // empty')
IGN=$(echo "$CFG" | jq -r '.services.web.develop.watch[0].ignore // [] | join(",")')

if [ "$ACT" != "sync" ] || [ "$TGT" != "/usr/share/nginx/html" ] || [[ "$IGN" != *"*.tmp"* ]]; then
  echo "FAIL: Expected action=sync, target=/usr/share/nginx/html, ignore=*.tmp in $FILE."
  exit 1
fi

echo "PASS: Compose watch sync action and ignore rules configured."
exit 0

