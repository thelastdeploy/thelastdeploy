#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/runc-exec/output.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "runc-exec-ok" ]; then
  echo "FAIL: $OUT must contain 'runc-exec-ok' from runc run cr-runc-demo."
  exit 1
fi

echo "PASS: Disposable bundle executed directly through runc."

