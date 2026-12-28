#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/socket-perms/socket-audit.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(stat -c '%a %U:%G' /var/run/docker.sock)
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: /var/run/docker.sock permissions audited."

