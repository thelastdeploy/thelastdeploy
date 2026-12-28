#!/usr/bin/env bash
set -euo pipefail

RESP="$HOME/rti-labs/api-create/create-resp.json"
if [ ! -f "$RESP" ] || ! jq -e '.Id' "$RESP" >/dev/null 2>&1; then
  echo "FAIL: $RESP must contain the container Id returned by POST /containers/create."
  exit 1
fi

if [ "$(docker inspect --format '{{.State.Running}}' rti-api-ctr 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'rti-api-ctr' is not running."
  exit 1
fi

echo "PASS: Container created and started directly via Docker Engine REST API."

