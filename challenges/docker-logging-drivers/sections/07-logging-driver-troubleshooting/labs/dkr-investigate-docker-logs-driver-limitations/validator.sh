#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/log-labs/lim/limitations.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "log-lim-none=unavailable" "$OUT" || ! grep -qx "log-lim-nocache=unavailable" "$OUT"; then
  echo "FAIL: $OUT must contain 'log-lim-none=unavailable' and 'log-lim-nocache=unavailable'."
  exit 1
fi

echo "PASS: docker logs driver limitations investigated and recorded."

