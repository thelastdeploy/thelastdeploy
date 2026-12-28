#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-go:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-go:1.0' not found."
  exit 1
fi

OUT=$(docker run --rm msb-go:1.0 2>/dev/null | tr -d '\r\n' || true)
if [ "$OUT" != "go-multistage-ok" ]; then
  echo "FAIL: Expected 'docker run --rm msb-go:1.0' to print 'go-multistage-ok', got '$OUT'."
  exit 1
fi

if docker run --rm --entrypoint sh msb-go:1.0 -c 'command -v go' >/dev/null 2>&1; then
  echo "FAIL: 'go' toolchain should not be present in the final runtime image."
  exit 1
fi

echo "PASS: Go multi-stage build compiled and packaged cleanly."

