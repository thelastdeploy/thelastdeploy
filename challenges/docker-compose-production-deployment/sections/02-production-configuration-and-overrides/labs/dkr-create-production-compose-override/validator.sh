#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/prod-override"
cd "$DIR"

if [ ! -f "$DIR/compose.prod.yaml" ]; then
  echo "FAIL: compose.prod.yaml not found."
  exit 1
fi

RUNNING=$(docker compose -f compose.yaml -f compose.prod.yaml ps --status running --services 2>/dev/null || true)
if ! echo "$RUNNING" | grep -qx "api"; then
  echo "FAIL: Service 'api' is not running."
  exit 1
fi

APP_ENV=$(docker compose -f compose.yaml -f compose.prod.yaml exec -T api printenv APP_ENV 2>/dev/null | tr -d '\r\n' || true)
if [ "$APP_ENV" != "production" ]; then
  echo "FAIL: Expected APP_ENV=production in 'api', got '$APP_ENV'."
  exit 1
fi

RESTART=$(docker inspect --format '{{.HostConfig.RestartPolicy.Name}}' "$(docker compose -f compose.yaml -f compose.prod.yaml ps -q api)" 2>/dev/null || true)
if [ "$RESTART" != "unless-stopped" ]; then
  echo "FAIL: Expected restart policy 'unless-stopped', got '$RESTART'."
  exit 1
fi

echo "PASS: Production override compose.prod.yaml applied."

