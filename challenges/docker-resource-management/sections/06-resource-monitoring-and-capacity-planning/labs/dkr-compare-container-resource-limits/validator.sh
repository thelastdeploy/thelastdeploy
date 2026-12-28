#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/res-labs/compare-lim/unbounded.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

VAL=$(tr -d '\r\n' < "$OUT")
if [ "$VAL" != "res-lim-2" ]; then
  echo "FAIL: Expected 'res-lim-2' in $OUT, got '$VAL'."
  exit 1
fi

echo "PASS: Unbounded container 'res-lim-2' identified."

