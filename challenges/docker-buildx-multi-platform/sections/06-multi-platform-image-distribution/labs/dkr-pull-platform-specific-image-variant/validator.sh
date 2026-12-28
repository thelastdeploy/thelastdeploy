#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/bx-labs/pull-variant/pulled-arch.txt"
ARCH=$(docker image inspect --format '{{.Os}}/{{.Architecture}}' localhost:5000/pull-test:1.0 2>/dev/null || true)

if [ "$ARCH" != "linux/arm64" ]; then
  echo "FAIL: Expected local localhost:5000/pull-test:1.0 to be linux/arm64, got '$ARCH'."
  exit 1
fi

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "linux/arm64" ]; then
  echo "FAIL: $OUT must contain 'linux/arm64'."
  exit 1
fi

echo "PASS: Pulled linux/arm64 variant from multi-platform tag."

