#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/resp/engine-runtime.txt"
EXPECTED=$(docker info --format 'runtime={{.DefaultRuntime}} driver={{.Driver}}')

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: Engine runtime and storage driver inspected."

