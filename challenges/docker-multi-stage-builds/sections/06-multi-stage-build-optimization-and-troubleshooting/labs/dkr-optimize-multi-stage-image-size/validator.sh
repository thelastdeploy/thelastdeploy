#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-slim:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-slim:1.0' not found."
  exit 1
fi

SIZE=$(docker image inspect --format '{{.Size}}' msb-slim:1.0)
if [ "$SIZE" -ge 15728640 ]; then
  echo "FAIL: msb-slim:1.0 is $SIZE bytes (>= 15 MB). Copy only /build/dist/service.bin, not /build."
  exit 1
fi

SVC=$(docker run --rm msb-slim:1.0 cat /app/service.bin 2>/dev/null | tr -d '\r\n' || true)
if [ "$SVC" != "slim-service-v1" ]; then
  echo "FAIL: Expected /app/service.bin to contain 'slim-service-v1', got '$SVC'."
  exit 1
fi

echo "PASS: Final image size optimized to $SIZE bytes."

