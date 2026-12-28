#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/mount-secrets"
cd "$DIR"

CID=$(docker compose ps -q backend 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'backend' is not running."
  exit 1
fi

VAL=$(docker exec "$CID" cat /run/secrets/custom_db_pass 2>/dev/null | tr -d '\r\n' || true)
if [ "$VAL" != "dummy-db-pass-456" ]; then
  echo "FAIL: Expected /run/secrets/custom_db_pass to contain 'dummy-db-pass-456', got '$VAL'."
  exit 1
fi

CFG=$(docker compose config --format json 2>/dev/null || true)
if ! echo "$CFG" | grep -q '"target": "/run/secrets/custom_db_pass"' || ! echo "$CFG" | grep -qE '"mode":\s*("0?400"|256)'; then
  echo "FAIL: compose.yaml must configure long-syntax secret target '/run/secrets/custom_db_pass' and mode 0400."
  exit 1
fi

echo "PASS: Secret mounted at custom target with mode 0400."

