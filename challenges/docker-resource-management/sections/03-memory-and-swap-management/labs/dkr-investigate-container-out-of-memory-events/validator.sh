#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/res-labs/oom/oom-report.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(docker inspect --format 'oom={{.State.OOMKilled}} exit={{.State.ExitCode}}' res-oom-sample)
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Container OOM event state inspected and recorded."

