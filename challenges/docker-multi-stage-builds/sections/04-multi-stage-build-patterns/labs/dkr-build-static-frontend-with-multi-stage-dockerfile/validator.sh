#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-frontend:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-frontend:1.0' not found."
  exit 1
fi

HTML=$(docker run --rm msb-frontend:1.0 cat /usr/share/nginx/html/index.html 2>/dev/null | tr -d '\r\n' || true)
if [ "$HTML" != "<h1>Frontend v2.0</h1>" ]; then
  echo "FAIL: Expected /usr/share/nginx/html/index.html to contain '<h1>Frontend v2.0</h1>', got '$HTML'."
  exit 1
fi

if docker run --rm msb-frontend:1.0 test -e /src/index.html.tmpl 2>/dev/null; then
  echo "FAIL: Build source /src/index.html.tmpl leaked into final nginx image."
  exit 1
fi

echo "PASS: Static frontend multi-stage build verified."

