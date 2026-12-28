#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/corr-ev/correlated.txt"
EXIT_C=$(docker inspect --format '{{.State.ExitCode}}' rti-corr-ctr 2>/dev/null || echo "")

if [ ! -f "$OUT" ] || ! grep -qx "event=die" "$OUT" || ! grep -qx "exit=$EXIT_C" "$OUT"; then
  echo "FAIL: $OUT must contain 'event=die' and 'exit=$EXIT_C'."
  exit 1
fi

echo "PASS: Engine die event correlated with container ExitCode."

