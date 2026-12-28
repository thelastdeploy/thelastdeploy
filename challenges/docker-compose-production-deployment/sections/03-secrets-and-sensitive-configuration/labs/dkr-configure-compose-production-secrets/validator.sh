#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/prod-secrets"
cd "$DIR"

CID=$(docker compose ps -q api 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'api' is not running."
  exit 1
fi

VAL=$(docker exec "$CID" cat /run/secrets/api_key 2>/dev/null | tr -d '\r\n' || true)
if [ "$VAL" != "dummy-prod-key-789" ]; then
  echo "FAIL: Expected /run/secrets/api_key to contain 'dummy-prod-key-789', got '$VAL'."
  exit 1
fi

echo "PASS: Compose production secret configured and mounted at /run/secrets/api_key."

