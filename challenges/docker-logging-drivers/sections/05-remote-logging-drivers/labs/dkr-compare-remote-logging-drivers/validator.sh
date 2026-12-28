#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/log-labs/cmp-remote/remote-summary.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

for line in "log-rem-syslog=syslog" "log-rem-fluentd=fluentd" "log-rem-gelf=gelf"; do
  if ! grep -qx "$line" "$OUT"; then
    echo "FAIL: Missing '$line' in $OUT."
    exit 1
  fi
done

echo "PASS: Remote logging drivers inspected and compared."

