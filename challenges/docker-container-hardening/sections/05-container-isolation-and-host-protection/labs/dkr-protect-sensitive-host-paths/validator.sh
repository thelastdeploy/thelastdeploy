#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-path-risk 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-path-risk' is not running."
  exit 1
fi

MOUNTS=$(docker inspect --format '{{json .Mounts}}' hrd-path-risk)
if echo "$MOUNTS" | jq -e '.[] | select(.Source=="/etc")' >/dev/null 2>&1; then
  echo "FAIL: Host /etc is still mounted inside hrd-path-risk."
  exit 1
fi

if ! echo "$MOUNTS" | jq -e '.[] | select(.Destination=="/etc/app" and .RW==false)' >/dev/null 2>&1; then
  echo "FAIL: Expected read-only mount at /etc/app (RW=false)."
  exit 1
fi

echo "PASS: Sensitive host /etc mount removed and replaced with scoped :ro mount."

