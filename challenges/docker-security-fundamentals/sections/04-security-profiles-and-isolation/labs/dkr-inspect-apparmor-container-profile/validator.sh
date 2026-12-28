#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/apparmor/apparmor-status.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED="apparmor=$(docker inspect --format '{{.AppArmorProfile}}' sec-aa-demo)"
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Container AppArmor profile inspected and recorded."

