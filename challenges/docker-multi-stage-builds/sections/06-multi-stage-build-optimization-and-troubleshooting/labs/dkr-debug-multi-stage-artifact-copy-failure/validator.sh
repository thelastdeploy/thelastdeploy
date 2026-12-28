#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-copy-fixed:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-copy-fixed:1.0' not found."
  exit 1
fi

VAL=$(docker run --rm msb-copy-fixed:1.0 cat /app/service.bin 2>/dev/null | tr -d '\r\n' || true)
if [ "$VAL" != "fixed-artifact" ]; then
  echo "FAIL: Expected /app/service.bin to contain 'fixed-artifact', got '$VAL'."
  exit 1
fi

echo "PASS: Multi-stage COPY --from failure diagnosed and fixed."

