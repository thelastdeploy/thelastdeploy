#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 01-compose-variable-interpolation / dkr-use-variable-interpolation-in-compose
set -euo pipefail

SRC="$HOME/ce-labs/interp/compose.yaml"
REND="$HOME/ce-labs/interp_rendered.json"

if [ ! -f "$SRC" ] || ! grep -q '${ALPINE_TAG}' "$SRC"; then
  echo "FAIL: Expected '\${ALPINE_TAG}' in $SRC."
  exit 1
fi

if [ ! -f "$REND" ] || ! jq empty "$REND" >/dev/null 2>&1; then
  echo "FAIL: $REND missing or invalid JSON."
  exit 1
fi

IMG=$(jq -r '.services.web.image // empty' "$REND")
if [ "$IMG" != "alpine:3.18.5" ]; then
  echo "FAIL: Expected resolved image 'alpine:3.18.5', got '${IMG:-<missing>}'."
  exit 1
fi

echo "PASS: Variable interpolation verified."
exit 0

