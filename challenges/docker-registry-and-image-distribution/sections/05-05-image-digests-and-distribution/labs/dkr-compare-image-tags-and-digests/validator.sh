#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 05-image-digests-and-distribution / dkr-compare-image-tags-and-digests
set -euo pipefail

FILE="$HOME/reg-labs/compare_digests.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_V1=$(docker image inspect localhost:5000/dist/app:v1 --format '{{index .RepoDigests 0}}' | cut -d'@' -f2)
EXP_V2=$(docker image inspect localhost:5000/dist/app:v2 --format '{{index .RepoDigests 0}}' | cut -d'@' -f2)

ACT_V1=$(grep -E '^v1_digest=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_V2=$(grep -E '^v2_digest=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_V1" != "$EXP_V1" ]; then
  echo "FAIL: Expected v1_digest='$EXP_V1', got '${ACT_V1:-<missing>}'."
  exit 1
fi

if [ "$ACT_V2" != "$EXP_V2" ]; then
  echo "FAIL: Expected v2_digest='$EXP_V2', got '${ACT_V2:-<missing>}'."
  exit 1
fi

echo "PASS: Image tags and digests compared accurately."
exit 0

