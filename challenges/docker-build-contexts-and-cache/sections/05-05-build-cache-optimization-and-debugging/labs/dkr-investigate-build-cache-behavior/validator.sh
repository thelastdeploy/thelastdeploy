#!/bin/bash
# validator.sh — docker-build-contexts-and-cache / 05-build-cache-optimization-and-debugging / dkr-investigate-build-cache-behavior
set -euo pipefail

FILE="$HOME/bc-labs/bust_result.txt"

if ! docker image inspect bc-bust:1.0 >/dev/null 2>&1 || ! docker image inspect bc-bust:2.0 >/dev/null 2>&1; then
  echo "FAIL: Both bc-bust:1.0 and bc-bust:2.0 must exist."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_V1=$(docker run --rm bc-bust:1.0 cat /s1.txt | tr -d '\r\n' | xargs)
EXP_V2=$(docker run --rm bc-bust:2.0 cat /s1.txt | tr -d '\r\n' | xargs)

ACT_V1=$(grep -E '^v1=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_V2=$(grep -E '^v2=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$EXP_V1" != "step1-1" ] || [ "$EXP_V2" != "step1-2" ]; then
  echo "FAIL: Expected bc-bust:1.0=/s1.txt='step1-1' and bc-bust:2.0=/s1.txt='step1-2'."
  exit 1
fi

if [ "$ACT_V1" != "$EXP_V1" ] || [ "$ACT_V2" != "$EXP_V2" ]; then
  echo "FAIL: bust_result.txt does not match image outputs."
  exit 1
fi

echo "PASS: Build cache invalidation via ARG verified."
exit 0

