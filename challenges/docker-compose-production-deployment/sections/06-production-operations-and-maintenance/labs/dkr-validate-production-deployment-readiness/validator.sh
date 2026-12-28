#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/readiness"
cd "$DIR"

if ! docker compose -f compose.yaml -f compose.prod.yaml config -q 2>/dev/null; then
  echo "FAIL: docker compose -f compose.yaml -f compose.prod.yaml config -q still fails."
  exit 1
fi

if [ ! -f "$DIR/readiness.txt" ] || [ "$(tr -d '\r\n' < "$DIR/readiness.txt")" != "READY" ]; then
  echo "FAIL: $DIR/readiness.txt must contain 'READY'."
  exit 1
fi

echo "PASS: Production Compose configuration validated and marked READY."

