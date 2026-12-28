#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/control-recreate"
cd "$DIR"

ORIG_DB=$(cat "$DIR/.orig_db_cid")
ORIG_API=$(cat "$DIR/.orig_api_cid")
CUR_DB=$(docker compose ps -q db 2>/dev/null || true)
CUR_API=$(docker compose ps -q api 2>/dev/null || true)

if [ "$CUR_DB" != "$ORIG_DB" ]; then
  echo "FAIL: 'db' container was recreated ($ORIG_DB -> $CUR_DB). Use --no-deps when updating 'api'."
  exit 1
fi

if [ -z "$CUR_API" ] || [ "$CUR_API" = "$ORIG_API" ]; then
  echo "FAIL: 'api' container was not recreated."
  exit 1
fi

REV=$(docker exec "$CUR_API" printenv API_REV 2>/dev/null | tr -d '\r\n' || true)
if [ "$REV" != "2" ]; then
  echo "FAIL: Expected API_REV=2 in 'api', got '$REV'."
  exit 1
fi

echo "PASS: Service 'api' recreated with --no-deps while 'db' remained untouched."

