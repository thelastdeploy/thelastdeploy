#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/edge-proxy"
cd "$DIR"

for svc in edge backend; do
  if [ -z "$(docker compose ps -q "$svc" 2>/dev/null || true)" ]; then
    echo "FAIL: Service '$svc' is not running."
    exit 1
  fi
done

RESP=$(curl -fsS http://localhost:8102/ 2>/dev/null | tr -d '\r\n' || true)
if [ "$RESP" != "backend-prod-ok" ]; then
  echo "FAIL: Expected 'backend-prod-ok' from http://localhost:8102/, got '$RESP'."
  exit 1
fi

echo "PASS: Production edge reverse proxy serving internal backend."

