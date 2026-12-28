#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/api-endpoints/containers.json"
if [ ! -f "$OUT" ] || ! jq -e '.[] | select(.Names[] | contains("rti-api-watch"))' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain valid /containers/json output including rti-api-watch."
  exit 1
fi

echo "PASS: Docker Engine API /containers/json queried directly."

