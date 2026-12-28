#!/bin/bash
# validator.sh — dockerfile-fundamentals / 04-docker-image-layers-and-build-behavior / dkr-inspect-dockerfile-image-layers
set -euo pipefail

FILE="$HOME/df-labs/layer_count.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker image inspect df-layers-target:1.0 --format '{{len .RootFS.Layers}}')
ACT=$(tr -d '\r\n' < "$FILE" | xargs)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: Expected layer count '$EXP', got '$ACT'."
  exit 1
fi

echo "PASS: Image layer count verified."
exit 0

