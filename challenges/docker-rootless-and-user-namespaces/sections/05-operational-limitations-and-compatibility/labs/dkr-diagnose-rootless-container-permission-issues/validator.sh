#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/rl-labs/perm-issue/shared"
FILE="$DIR/status.txt"

if [ "$(stat -c '%u:%g' "$DIR")" != "1000:1000" ]; then
  echo "FAIL: $DIR is not owned by 1000:1000."
  exit 1
fi

if [ ! -f "$FILE" ] || [ "$(tr -d '\r\n' < "$FILE")" != "perm-fixed-ok" ]; then
  echo "FAIL: $FILE missing or does not contain 'perm-fixed-ok'."
  exit 1
fi

echo "PASS: Bind-mount ownership fixed and container wrote status.txt."

