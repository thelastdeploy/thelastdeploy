#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/msb-labs/minimal-runtime/Dockerfile"
if ! grep -qiE "^FROM scratch" "$DF"; then
  echo "FAIL: $DF must use 'FROM scratch' for the final runtime stage."
  exit 1
fi

if ! docker image inspect msb-minimal:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-minimal:1.0' not found."
  exit 1
fi

OUT=$(docker run --rm msb-minimal:1.0 2>/dev/null | tr -d '\r\n' || true)
if [ "$OUT" != "minimal-ok" ]; then
  echo "FAIL: Expected 'docker run --rm msb-minimal:1.0' to output 'minimal-ok', got '$OUT'."
  exit 1
fi

echo "PASS: Minimal FROM scratch runtime image built and verified."

