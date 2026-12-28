#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/prebuilt-deploy"
cd "$DIR"

if grep -q "build:" "$DIR/compose.yaml"; then
  echo "FAIL: compose.yaml still contains a 'build:' directive."
  exit 1
fi

RESP=$(curl -fsS http://localhost:8104/ 2>/dev/null | tr -d '\r\n' || true)
if [ "$RESP" != "prebuilt-v1.0.0" ]; then
  echo "FAIL: Expected 'prebuilt-v1.0.0' from http://localhost:8104/, got '$RESP'."
  exit 1
fi

echo "PASS: Stack deployed from prebuilt image without building."

