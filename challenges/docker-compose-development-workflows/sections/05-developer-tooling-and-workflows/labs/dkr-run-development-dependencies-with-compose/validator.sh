#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/cdw-labs/dev-deps"
cd "$PROJECT_DIR"

RUNNING=$(docker compose ps --status running --services 2>/dev/null || true)
if ! echo "$RUNNING" | grep -qx "cache"; then
  echo "FAIL: Service 'cache' is not running."
  exit 1
fi

if ! echo "$RUNNING" | grep -qx "queue"; then
  echo "FAIL: Service 'queue' is not running."
  exit 1
fi

if echo "$RUNNING" | grep -qx "app"; then
  echo "FAIL: Service 'app' should NOT be running; start only 'cache' and 'queue'."
  exit 1
fi

if ! curl -fsS http://localhost:8095/ >/dev/null 2>&1; then
  echo "FAIL: 'cache' is not reachable on http://localhost:8095/."
  exit 1
fi

echo "PASS: Only dependency services 'cache' and 'queue' are running."

