#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 02-image-naming-and-tagging / dkr-inspect-image-references
set -euo pipefail

FILE="$HOME/reg-labs/ref_info.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_ID=$(docker image inspect localhost:5000/team/app:1.0.0 --format '{{.Id}}')
ACT_ID=$(grep -E '^id=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_TAG=$(grep -E '^tag=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_ID" != "$EXP_ID" ]; then
  echo "FAIL: Expected id='$EXP_ID', got '${ACT_ID:-<missing>}'."
  exit 1
fi

if [ "$ACT_TAG" != "localhost:5000/team/app:1.0.0" ]; then
  echo "FAIL: Expected tag='localhost:5000/team/app:1.0.0', got '${ACT_TAG:-<missing>}'."
  exit 1
fi

echo "PASS: Image reference and ID inspected."
exit 0

