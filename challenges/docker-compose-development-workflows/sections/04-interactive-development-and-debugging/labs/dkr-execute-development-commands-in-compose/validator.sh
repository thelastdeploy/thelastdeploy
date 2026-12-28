#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/cdw-labs/exec-dev"
REPORT="$PROJECT_DIR/workspace/exec-report.txt"

cd "$PROJECT_DIR"
RUNNING=$(docker compose ps --status running --services 2>/dev/null || true)
if ! echo "$RUNNING" | grep -qx "app"; then
  echo "FAIL: Service 'app' is not running. Start it with docker compose up -d."
  exit 1
fi

if [ ! -f "$REPORT" ]; then
  echo "FAIL: $REPORT does not exist. Use docker compose exec app to create it."
  exit 1
fi

LINE1=$(sed -n '1p' "$REPORT" | tr -d '\r')
LINE2=$(sed -n '2p' "$REPORT" | tr -d '\r')

if [ "$LINE1" != "development" ] || [ "$LINE2" != "dev-app" ]; then
  echo "FAIL: Expected line 1 'development' and line 2 'dev-app' in $REPORT, got '$LINE1' / '$LINE2'."
  exit 1
fi

echo "PASS: Executed development inspection inside running 'app' service."

