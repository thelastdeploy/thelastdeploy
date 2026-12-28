#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/msb-labs/basic/Dockerfile"
FROM_COUNT=$(grep -cE "^FROM " "$DF" || true)
if [ "$FROM_COUNT" -lt 2 ]; then
  echo "FAIL: $DF must have at least two FROM instructions."
  exit 1
fi

if ! docker image inspect msb-basic:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-basic:1.0' not found."
  exit 1
fi

REL=$(docker run --rm msb-basic:1.0 cat /app/release.txt 2>/dev/null | tr -d '\r\n' || true)
if [ "$REL" != "release-1.0" ]; then
  echo "FAIL: Expected /app/release.txt to contain 'release-1.0', got '$REL'."
  exit 1
fi

if docker run --rm msb-basic:1.0 test -e /build/build-only.tmp 2>/dev/null; then
  echo "FAIL: /build/build-only.tmp leaked into the final image."
  exit 1
fi

echo "PASS: Multi-stage Dockerfile built msb-basic:1.0 cleanly."

