#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 06-compose-configuration-reuse-and-extensions / dkr-organize-reusable-compose-fragments
set -euo pipefail

REND="$HOME/cmp-labs/fragments_rendered.json"

if [ ! -f "$REND" ] || [ ! -s "$REND" ]; then
  echo "FAIL: $REND not found or is empty."
  exit 1
fi

if ! jq empty "$REND" >/dev/null 2>&1; then
  echo "FAIL: $REND is not valid JSON."
  exit 1
fi

for svc in svc-1 svc-2; do
  IMG=$(jq -r --arg s "$svc" '.services[$s].image // empty' "$REND")
  if [ "$IMG" != "alpine:3.18.5" ]; then
    echo "FAIL: Expected service '$svc' with image 'alpine:3.18.5' in $REND."
    exit 1
  fi
done

echo "PASS: Reusable Compose fragments organized and rendered."
exit 0

