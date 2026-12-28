#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/isolate-net"
cd "$DIR"

DB_CID=$(docker compose ps -q db 2>/dev/null || true)
PROXY_CID=$(docker compose ps -q proxy 2>/dev/null || true)
if [ -z "$DB_CID" ] || [ -z "$PROXY_CID" ]; then
  echo "FAIL: Both 'proxy' and 'db' services must be running."
  exit 1
fi

NET_NAME=$(docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}' "$DB_CID" | awk '{print $1}')
NET_COUNT=$(docker inspect --format '{{len .NetworkSettings.Networks}}' "$DB_CID")
if [ "$NET_COUNT" -ne 1 ]; then
  echo "FAIL: 'db' should be attached to exactly 1 network (app_internal), found $NET_COUNT."
  exit 1
fi

IS_INTERNAL=$(docker network inspect --format '{{.Internal}}' "$NET_NAME" 2>/dev/null || echo "false")
if [ "$IS_INTERNAL" != "true" ]; then
  echo "FAIL: Network '$NET_NAME' attached to 'db' must have internal: true."
  exit 1
fi

echo "PASS: Internal service 'db' isolated on internal: true network."

