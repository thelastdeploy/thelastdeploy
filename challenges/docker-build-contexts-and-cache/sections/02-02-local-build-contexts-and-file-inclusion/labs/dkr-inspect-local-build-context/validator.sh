#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 02-local-build-contexts-and-file-inclusion / dkr-inspect-local-build-context
set -euo pipefail

FILE="$HOME/bc-labs/context_files.txt"

if ! docker image inspect bc-inspect:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-inspect:1.0' not found."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker run --rm bc-inspect:1.0 find /ctx -type f | sort)
ACT=$(tr -d '\r' < "$FILE" | sed '/^$/d' | sort)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: context_files.txt does not match files inside bc-inspect:1.0."
  exit 1
fi

echo "PASS: Build context files inspected and recorded."
exit 0

