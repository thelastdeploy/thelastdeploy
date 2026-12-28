#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/cdw-labs/debug-app"
cd "$PROJECT_DIR"

RUNNING=$(docker compose ps --status running --services 2>/dev/null || true)
if ! echo "$RUNNING" | grep -qx "web"; then
  echo "FAIL: Service 'web' is not running."
  exit 1
fi

RESP=$(curl -fsS http://localhost:8094/ 2>/dev/null | tr -d '\r\n' || true)
if [ "$RESP" != "debug-ok" ]; then
  echo "FAIL: Expected 'debug-ok' from http://localhost:8094/, got '$RESP'."
  exit 1
fi

echo "PASS: Service 'web' is serving 'debug-ok' from the fixed mount path."

