#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 03-container-filesystem-investigation / dkr-explore-container-filesystem
set -euo pipefail

FILE="$HOME/insp-labs/fs_diff.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker diff insp-fs-app | sort)
ACT=$(tr -d '\r' < "$FILE" | sed '/^$/d' | sort)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: fs_diff.txt does not match 'docker diff insp-fs-app'."
  exit 1
fi

echo "PASS: Container filesystem diff captured."
exit 0

