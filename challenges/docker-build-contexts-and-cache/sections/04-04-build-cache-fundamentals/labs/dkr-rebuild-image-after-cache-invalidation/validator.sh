#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 04-build-cache-fundamentals / dkr-rebuild-image-after-cache-invalidation
set -euo pipefail

FILE="$HOME/bc-labs/rebuild_ids.txt"

if ! docker image inspect bc-rebuild:1.1 >/dev/null 2>&1; then
  echo "FAIL: Image 'bc-rebuild:1.1' not found."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_OLD=$(docker image inspect bc-rebuild:1.0 --format '{{.Id}}')
EXP_NEW=$(docker image inspect bc-rebuild:1.1 --format '{{.Id}}')

ACT_OLD=$(grep -E '^old_id=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_NEW=$(grep -E '^new_id=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_OLD" != "$EXP_OLD" ] || [ "$ACT_NEW" != "$EXP_NEW" ]; then
  echo "FAIL: Image IDs in $FILE do not match bc-rebuild:1.0 and bc-rebuild:1.1."
  exit 1
fi

if [ "$EXP_OLD" = "$EXP_NEW" ]; then
  echo "FAIL: bc-rebuild:1.1 reused the exact same image ID as bc-rebuild:1.0 (did you use --no-cache?)."
  exit 1
fi

echo "PASS: Image rebuilt cleanly with --no-cache."
exit 0

