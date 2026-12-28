#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect bk-debug-fixed:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-debug-fixed:1.0' not found."
  exit 1
fi

CONF=$(docker run --rm bk-debug-fixed:1.0 cat /etc/app.conf 2>/dev/null | tr -d '\r\n' || true)
if [ "$CONF" != "app-config=prod" ]; then
  echo "FAIL: Expected /etc/app.conf to contain 'app-config=prod', got '$CONF'."
  exit 1
fi

echo "PASS: BuildKit build failure diagnosed and fixed."

