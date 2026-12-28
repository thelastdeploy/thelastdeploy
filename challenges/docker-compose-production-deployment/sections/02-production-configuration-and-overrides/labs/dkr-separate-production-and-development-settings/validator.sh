#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/sep-dev-prod"
cd "$DIR"

if [ ! -f "$DIR/compose.override.yaml" ] || [ ! -f "$DIR/compose.prod.yaml" ]; then
  echo "FAIL: Both compose.override.yaml and compose.prod.yaml must exist."
  exit 1
fi

CID=$(docker compose -f compose.yaml -f compose.prod.yaml ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' is not running in production mode."
  exit 1
fi

if docker exec "$CID" test -d /app/dev-src 2>/dev/null; then
  echo "FAIL: /app/dev-src bind mount is still active in production! Remove it from compose.yaml."
  exit 1
fi

APP_ENV=$(docker exec "$CID" printenv APP_ENV 2>/dev/null | tr -d '\r\n' || true)
if [ "$APP_ENV" != "production" ]; then
  echo "FAIL: Expected APP_ENV=production in 'app', got '$APP_ENV'."
  exit 1
fi

echo "PASS: Development settings separated and production stack running cleanly."

