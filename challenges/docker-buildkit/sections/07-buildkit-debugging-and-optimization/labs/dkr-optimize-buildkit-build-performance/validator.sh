#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/bk-labs/optimize-bk"
DF="$DIR/Dockerfile"
REBUILD="$DIR/rebuild.log"

if ! grep -q "type=cache" "$DF"; then
  echo "FAIL: $DF must use --mount=type=cache."
  exit 1
fi

RUN_LINE=$(grep -n "^RUN " "$DF" | head -n1 | cut -d: -f1 || true)
COPY_LINE=$(grep -n "^COPY app.txt" "$DF" | head -n1 | cut -d: -f1 || true)
if [ -z "$RUN_LINE" ] || [ -z "$COPY_LINE" ] || [ "$RUN_LINE" -gt "$COPY_LINE" ]; then
  echo "FAIL: Stable RUN step must appear before COPY app.txt in $DF."
  exit 1
fi

if ! docker image inspect bk-optimized:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-optimized:1.0' not found."
  exit 1
fi

APP_VAL=$(docker run --rm bk-optimized:1.0 cat /app/app.txt 2>/dev/null | tr -d '\r\n' || true)
if [ "$APP_VAL" != "v2" ]; then
  echo "FAIL: Expected /app/app.txt in bk-optimized:1.0 to be 'v2' after rebuild, got '$APP_VAL'."
  exit 1
fi

if [ ! -f "$REBUILD" ] || ! grep -q "CACHED" "$REBUILD"; then
  echo "FAIL: Expected rebuild.log to show CACHED for the stable RUN step."
  exit 1
fi

echo "PASS: BuildKit Dockerfile optimized with instruction ordering and cache mount."

