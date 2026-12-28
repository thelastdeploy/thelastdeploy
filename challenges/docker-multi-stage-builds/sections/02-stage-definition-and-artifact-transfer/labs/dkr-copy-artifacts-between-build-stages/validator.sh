#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-transfer:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-transfer:1.0' not found."
  exit 1
fi

API=$(docker run --rm msb-transfer:1.0 cat /app/api.bin 2>/dev/null | tr -d '\r\n' || true)
HTML=$(docker run --rm msb-transfer:1.0 cat /app/public/index.html 2>/dev/null | tr -d '\r\n' || true)

if [ "$API" != "api-binary" ] || [ "$HTML" != "<h1>frontend</h1>" ]; then
  echo "FAIL: Expected /app/api.bin ('api-binary') and /app/public/index.html ('<h1>frontend</h1>'), got '$API' / '$HTML'."
  exit 1
fi

echo "PASS: Artifacts copied from both backend and frontend stages."

