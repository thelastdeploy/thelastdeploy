#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-err/diagnosis.txt"
EXPECTED=$(docker inspect --format 'exit={{.State.ExitCode}} err={{.State.Error}}' cr-ctrd-err)

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: containerd/runc runtime error diagnosed."

