#!/usr/bin/env bash
set -euo pipefail

RESP=$(curl -fsS http://localhost:8106/ 2>/dev/null | tr -d '\r\n' || true)
if [ "$RESP" != "healthy-v1.0.0" ]; then
  echo "FAIL: Expected 'healthy-v1.0.0' from http://localhost:8106/, got '$RESP'."
  exit 1
fi

echo "PASS: Production service rolled back to cpd-app:1.0.0."

