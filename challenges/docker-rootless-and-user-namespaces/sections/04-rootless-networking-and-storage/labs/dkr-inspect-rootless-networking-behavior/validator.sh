#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/net-behavior/gateway.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(docker exec rl-net-demo ip route | awk '/default/{print $3}' | tr -d '\r\n')
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected gateway '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Container default gateway inspected and recorded."

