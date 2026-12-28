#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 04-formatting-and-customizing-output / dkr-format-container-list-output
set -euo pipefail

FILE="$HOME/docker-cli/formatted_ps.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker ps --filter name=cli-fmt- --format '{{.Names}}|{{.Image}}|{{.State}}' | sort)
ACT=$(tr -d '\r' < "$FILE" | sed '/^$/d' | sort)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: formatted_ps.txt mismatch."
  exit 1
fi

echo "PASS: Formatted container list output verified."
exit 0

