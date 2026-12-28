#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/failed-svc"
cd "$DIR"

RUNNING=$(docker compose ps --status running --services 2>/dev/null || true)
for svc in api worker; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running."
    exit 1
  fi
done

MODE=$(docker compose exec -T worker printenv WORKER_MODE 2>/dev/null | tr -d '\r\n' || true)
if [ "$MODE" != "active" ]; then
  echo "FAIL: Expected WORKER_MODE=active in 'worker', got '$MODE'."
  exit 1
fi

echo "PASS: Failed 'worker' service diagnosed, fixed, and recreated."

