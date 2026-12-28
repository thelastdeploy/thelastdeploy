#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/msb-labs/reusable-base/Dockerfile"
if ! grep -qiE "^FROM base AS builder" "$DF" || ! grep -qiE "^FROM base AS final" "$DF"; then
  echo "FAIL: $DF must inherit from 'base' in both 'builder' and 'final' stages."
  exit 1
fi

if ! docker image inspect msb-reusable:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-reusable:1.0' not found."
  exit 1
fi

SHARED=$(docker run --rm msb-reusable:1.0 cat /etc/shared-env 2>/dev/null | tr -d '\r\n' || true)
APP=$(docker run --rm msb-reusable:1.0 cat /app/app.txt 2>/dev/null | tr -d '\r\n' || true)

if [ "$SHARED" != "shared=true" ] || [ "$APP" != "built-from-base" ]; then
  echo "FAIL: Expected /etc/shared-env ('shared=true') and /app/app.txt ('built-from-base'), got '$SHARED' / '$APP'."
  exit 1
fi

echo "PASS: Reusable base stage inherited by builder and final stages."

