#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 06-docker-cli-productivity-and-automation / dkr-automate-resource-inspection-with-cli
set -euo pipefail

FILE="$HOME/docker-cli/auto_health.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker ps --filter name=cli-auto- --format '{{.Names}}:{{.State}}' | sort)
ACT=$(tr -d '\r' < "$FILE" | sed '/^$/d' | sort)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: auto_health.txt mismatch."
  exit 1
fi

echo "PASS: Automated CLI resource inspection verified."
exit 0

