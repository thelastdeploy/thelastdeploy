#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/exposure/exposed-container.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

VAL=$(tr -d '\r\n' < "$OUT")
if [ "$VAL" != "sec-risky-sock" ]; then
  echo "FAIL: Expected 'sec-risky-sock' in $OUT, got '$VAL'."
  exit 1
fi

echo "PASS: Container exposing /var/run/docker.sock identified."

