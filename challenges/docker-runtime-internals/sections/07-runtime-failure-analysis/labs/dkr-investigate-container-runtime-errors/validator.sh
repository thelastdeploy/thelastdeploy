#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/rt-errors/classification.txt"
E127=$(docker inspect --format '{{.State.ExitCode}}' rti-err-127)
EOOM=$(docker inspect --format '{{.State.OOMKilled}}' rti-err-oom)

if [ ! -f "$OUT" ] || ! grep -qx "rti-err-127=exit:$E127" "$OUT" || ! grep -qx "rti-err-oom=oom:$EOOM" "$OUT"; then
  echo "FAIL: $OUT must contain 'rti-err-127=exit:$E127' and 'rti-err-oom=oom:$EOOM'."
  exit 1
fi

echo "PASS: Container runtime errors classified."

