#!/bin/bash
# validator.sh — dockerfile-fundamentals / 04-docker-image-layers-and-build-behavior / dkr-compare-image-layer-structures
set -euo pipefail

FILE="$HOME/df-labs/layer_compare.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_M=$(docker image inspect df-cmp-multi:1.0 --format '{{len .RootFS.Layers}}')
EXP_S=$(docker image inspect df-cmp-single:1.0 --format '{{len .RootFS.Layers}}')

ACT_M=$(grep -E '^multi=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_S=$(grep -E '^single=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_M" != "$EXP_M" ]; then
  echo "FAIL: Expected multi='$EXP_M', got '${ACT_M:-<missing>}'."
  exit 1
fi

if [ "$ACT_S" != "$EXP_S" ]; then
  echo "FAIL: Expected single='$EXP_S', got '${ACT_S:-<missing>}'."
  exit 1
fi

echo "PASS: Multi-layer vs single-layer image comparison verified."
exit 0

