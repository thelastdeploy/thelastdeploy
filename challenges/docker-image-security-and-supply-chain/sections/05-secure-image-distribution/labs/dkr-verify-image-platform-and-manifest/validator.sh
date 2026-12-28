#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sc-labs/plat-verify/platform.txt"
EXPECTED=$(docker image inspect --format '{{.Os}}/{{.Architecture}}' sc-plat:1.0)

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: Image OS/Architecture verified."

