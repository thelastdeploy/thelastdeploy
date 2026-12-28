#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/exit-restart/restart-info.txt"
EXPECTED=$(docker inspect --format 'restarts={{.RestartCount}} exit={{.State.ExitCode}}' rti-restart-onfail)

if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: Container restart count and exit code analyzed."

