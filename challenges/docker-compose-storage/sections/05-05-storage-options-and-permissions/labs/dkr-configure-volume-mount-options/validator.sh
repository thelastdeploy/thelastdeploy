#!/bin/bash
# validator.sh — docker-compose-storage / 05-storage-options-and-permissions / dkr-configure-volume-mount-options
set -euo pipefail

FILE="$HOME/cs-labs/opts/compose.yaml"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE not found."
  exit 1
fi

NOCOPY=$(docker compose -f "$FILE" config --format json | jq -r '.services.app.volumes[0].volume.nocopy // empty')
if [ "$NOCOPY" != "true" ]; then
  echo "FAIL: Expected volume.nocopy=true in $FILE, got '${NOCOPY:-<missing>}'."
  exit 1
fi

CID=$(docker compose -p cs-opts ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-opts' is not running."
  exit 1
fi

echo "PASS: Volume mount option nocopy=true configured."
exit 0

