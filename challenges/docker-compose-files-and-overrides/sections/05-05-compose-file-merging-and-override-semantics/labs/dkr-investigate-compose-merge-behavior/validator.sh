#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 05-compose-file-merging-and-override-semantics / dkr-investigate-compose-merge-behavior
set -euo pipefail

FILE="$HOME/cmp-labs/merge_semantics.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

A=$(grep -E '^label_a=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
B=$(grep -E '^label_b=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
C=$(grep -E '^label_c=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
P=$(grep -E '^ports_count=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$A" != "1" ] || [ "$B" != "20" ] || [ "$C" != "30" ] || [ "$P" != "2" ]; then
  echo "FAIL: Expected label_a=1, label_b=20, label_c=30, ports_count=2 in $FILE."
  exit 1
fi

echo "PASS: Compose mapping vs sequence merge semantics verified."
exit 0

