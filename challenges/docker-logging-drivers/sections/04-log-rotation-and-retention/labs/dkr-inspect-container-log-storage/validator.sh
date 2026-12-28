#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/log-labs/log-storage/storage.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

LP=$(docker inspect --format '{{.LogPath}}' log-storage-demo)
SZ=$(stat -c '%s' "$LP")
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$LP $SZ" ]; then
  echo "FAIL: Expected '$LP $SZ' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Container log storage path and size inspected."

