#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-separated:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-separated:1.0' not found."
  exit 1
fi

OUT=$(docker run --rm msb-separated:1.0 cat /app/app.out 2>/dev/null | tr -d '\r\n' || true)
if [ "$OUT" != "runtime-artifact-v1" ]; then
  echo "FAIL: Expected /app/app.out to contain 'runtime-artifact-v1', got '$OUT'."
  exit 1
fi

if docker run --rm msb-separated:1.0 test -e /toolchain/build-toolchain.dat 2>/dev/null; then
  echo "FAIL: /toolchain/build-toolchain.dat leaked into the final runtime image."
  exit 1
fi

echo "PASS: Compiler/toolchain dependencies separated from runtime image."

