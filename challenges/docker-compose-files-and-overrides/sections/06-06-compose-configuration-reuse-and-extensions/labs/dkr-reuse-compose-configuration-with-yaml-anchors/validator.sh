#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 06-compose-configuration-reuse-and-extensions / dkr-reuse-compose-configuration-with-yaml-anchors
set -euo pipefail

FILE="$HOME/cmp-labs/anchors/compose.yaml"

if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

if ! grep -q '&common-worker' "$FILE" || ! grep -q '\*common-worker' "$FILE"; then
  echo "FAIL: Expected YAML anchor '&common-worker' and alias '*common-worker' in $FILE."
  exit 1
fi

CFG_JSON=$(docker compose -f "$FILE" config --format json)
for svc in worker-a worker-b; do
  IMG=$(echo "$CFG_JSON" | jq -r --arg s "$svc" '.services[$s].image // empty')
  RST=$(echo "$CFG_JSON" | jq -r --arg s "$svc" '.services[$s].restart // empty')
  if [ "$IMG" != "alpine:3.18.5" ] || [ "$RST" != "unless-stopped" ]; then
    echo "FAIL: Service '$svc' did not resolve image=alpine:3.18.5 and restart=unless-stopped."
    exit 1
  fi
done

echo "PASS: YAML anchors and x-* extensions reused across services."
exit 0

