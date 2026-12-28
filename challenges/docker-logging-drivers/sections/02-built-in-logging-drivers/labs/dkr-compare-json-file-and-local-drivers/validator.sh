#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/log-labs/cmp-drivers/comparison.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

if ! grep -qx "log-cmp-json=json-file" "$OUT" || ! grep -qx "log-cmp-local=local" "$OUT"; then
  echo "FAIL: $OUT must contain 'log-cmp-json=json-file' and 'log-cmp-local=local'."
  exit 1
fi

echo "PASS: json-file and local drivers compared."

