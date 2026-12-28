#!/usr/bin/env bash
set -euo pipefail

RESP=$(curl -fsS http://localhost:8105/ 2>/dev/null | tr -d '\r\n' || true)
if [ "$RESP" != "release-v2" ]; then
  echo "FAIL: Expected 'release-v2' from http://localhost:8105/, got '$RESP'."
  exit 1
fi

echo "PASS: Updated production image pulled and service recreated."

