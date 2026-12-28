#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 01-compose-variable-interpolation / dkr-configure-default-interpolation-values
set -euo pipefail

SRC="$HOME/ce-labs/defaults/compose.yaml"
REND="$HOME/ce-labs/defaults_rendered.json"

if [ ! -f "$SRC" ] || ! grep -q ':-' "$SRC"; then
  echo "FAIL: Expected default interpolation syntax ':-' in $SRC."
  exit 1
fi

if [ ! -f "$REND" ] || ! jq empty "$REND" >/dev/null 2>&1; then
  echo "FAIL: $REND missing or invalid JSON."
  exit 1
fi

IMG=$(jq -r '.services.web.image // empty' "$REND")
PORT=$(jq -r '.services.web.ports[0].published // empty' "$REND")

if [ "$IMG" != "alpine:3.18.5" ] || [ "$PORT" != "8093" ]; then
  echo "FAIL: Expected image='alpine:3.18.5' and published port='8093', got image='$IMG' port='$PORT'."
  exit 1
fi

echo "PASS: Default interpolation values verified."
exit 0

