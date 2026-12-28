#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/restrict-ports"
cd "$DIR"

ADMIN_CID=$(docker compose ps -q internal-admin 2>/dev/null || true)
METRICS_CID=$(docker compose ps -q metrics 2>/dev/null || true)
if [ -z "$ADMIN_CID" ] || [ -z "$METRICS_CID" ]; then
  echo "FAIL: Both internal-admin and metrics must be running."
  exit 1
fi

ADMIN_PORT=$(docker port "$ADMIN_CID" 80 2>/dev/null || true)
if [ -n "$ADMIN_PORT" ]; then
  echo "FAIL: internal-admin should have no published ports, found '$ADMIN_PORT'."
  exit 1
fi

METRICS_PORT=$(docker port "$METRICS_CID" 80 2>/dev/null | head -n1 || true)
if [ "$METRICS_PORT" != "127.0.0.1:8103" ]; then
  echo "FAIL: Expected metrics port 80 bound to '127.0.0.1:8103', got '$METRICS_PORT'."
  exit 1
fi

echo "PASS: Service port exposure restricted cleanly."

