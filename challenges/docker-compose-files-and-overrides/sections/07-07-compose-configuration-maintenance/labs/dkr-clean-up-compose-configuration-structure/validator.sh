#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 07-compose-configuration-maintenance / dkr-clean-up-compose-configuration-structure
set -euo pipefail

FILE="$HOME/cmp-labs/cleanup/compose.yaml"

if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

if grep -qE '^version:' "$FILE"; then
  echo "FAIL: Obsolete 'version:' field still present in $FILE."
  exit 1
fi

if ! grep -q '&service-defaults' "$FILE" || ! grep -q '\*service-defaults' "$FILE"; then
  echo "FAIL: Expected '&service-defaults' anchor and '*service-defaults' alias in $FILE."
  exit 1
fi

CFG_JSON=$(docker compose -f "$FILE" config --format json)
for svc in svc-a svc-b; do
  IMG=$(echo "$CFG_JSON" | jq -r --arg s "$svc" '.services[$s].image // empty')
  if [ "$IMG" != "alpine:3.18.5" ]; then
    echo "FAIL: Service '$svc' did not resolve image 'alpine:3.18.5'."
    exit 1
  fi
done

echo "PASS: Compose configuration cleaned up with x-service-defaults."
exit 0

