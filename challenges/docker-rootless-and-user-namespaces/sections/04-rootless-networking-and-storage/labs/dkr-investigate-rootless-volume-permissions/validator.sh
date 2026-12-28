#!/usr/bin/env bash
set -euo pipefail

FILE="$HOME/rl-labs/vol-perms/data/owner-test.txt"
if [ ! -f "$FILE" ]; then
  echo "FAIL: $FILE does not exist."
  exit 1
fi

OWN=$(stat -c '%u:%g' "$FILE")
VAL=$(tr -d '\r\n' < "$FILE")
if [ "$OWN" != "1000:1000" ] || [ "$VAL" != "uid-mapped-ok" ]; then
  echo "FAIL: Expected owner 1000:1000 and content 'uid-mapped-ok', got '$OWN' / '$VAL'."
  exit 1
fi

echo "PASS: Bind-mounted file created with 1000:1000 ownership."

