#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/audit-secrets"
cd "$DIR"

CID=$(docker compose ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' is not running."
  exit 1
fi

if docker exec "$CID" printenv DB_PASSWORD >/dev/null 2>&1; then
  echo "FAIL: DB_PASSWORD is still exposed as an environment variable inside 'app'."
  exit 1
fi

if ! docker exec "$CID" test -s /run/secrets/db_password 2>/dev/null; then
  echo "FAIL: /run/secrets/db_password not found or empty inside 'app'."
  exit 1
fi

echo "PASS: Plaintext DB_PASSWORD removed from environment and migrated to Compose secrets."

