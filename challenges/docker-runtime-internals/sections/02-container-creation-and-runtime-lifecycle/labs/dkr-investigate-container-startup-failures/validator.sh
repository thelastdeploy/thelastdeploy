#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/startup-fail/error.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(docker inspect --format 'exit={{.State.ExitCode}} err={{.State.Error}}' rti-fail-exec)
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Container startup failure exit code and OCI error recorded."

