#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/unshare-uts/uts.txt"
if [ ! -f "$OUT" ] || [ "$(tr -d '\r\n' < "$OUT")" != "ns-test-host" ]; then
  echo "FAIL: $OUT must contain 'ns-test-host'."
  exit 1
fi

if [ "$(hostname)" = "ns-test-host" ]; then
  echo "FAIL: Host hostname was changed; use unshare --uts instead of running hostname directly."
  exit 1
fi

echo "PASS: Isolated UTS namespace tested without altering host hostname."

