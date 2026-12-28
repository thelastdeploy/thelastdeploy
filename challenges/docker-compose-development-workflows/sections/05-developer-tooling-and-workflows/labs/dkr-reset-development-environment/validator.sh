#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/cdw-labs/reset-env"
cd "$PROJECT_DIR"

RUNNING=$(docker compose ps --status running --services 2>/dev/null || true)
if ! echo "$RUNNING" | grep -qx "app"; then
  echo "FAIL: Service 'app' is not running."
  exit 1
fi

if docker compose exec -T app test -f /data/STALE_DATA 2>/dev/null; then
  echo "FAIL: /data/STALE_DATA still exists. Did you remove named volumes with docker compose down -v?"
  exit 1
fi

if ! docker compose exec -T app test -f /data/FRESH_INIT 2>/dev/null; then
  echo "FAIL: /data/FRESH_INIT was not created after reset."
  exit 1
fi

echo "PASS: Development environment was cleanly reset and re-initialized."

