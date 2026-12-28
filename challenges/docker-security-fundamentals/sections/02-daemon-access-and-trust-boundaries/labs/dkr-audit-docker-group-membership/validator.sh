#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/group-audit/docker-group.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(getent group docker)
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: docker group membership audited."

