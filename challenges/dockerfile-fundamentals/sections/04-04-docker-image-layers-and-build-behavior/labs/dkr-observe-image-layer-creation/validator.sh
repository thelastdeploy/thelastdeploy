#!/bin/bash
# validator.sh — dockerfile-fundamentals / 04-docker-image-layers-and-build-behavior / dkr-observe-image-layer-creation
set -euo pipefail

if ! docker image inspect df-observe:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'df-observe:1.0' not found."
  exit 1
fi

S1=$(docker run --rm df-observe:1.0 cat /step1.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
S2=$(docker run --rm df-observe:1.0 cat /step2.txt 2>/dev/null | tr -d '\r\n' | xargs || true)

if [ "$S1" != "step1" ] || [ "$S2" != "step2" ]; then
  echo "FAIL: /step1.txt or /step2.txt missing or incorrect inside df-observe:1.0."
  exit 1
fi

docker image inspect alpine:3.18.5 >/dev/null 2>&1 || docker pull -q alpine:3.18.5 >/dev/null
BASE_LAYERS=$(docker image inspect alpine:3.18.5 --format '{{len .RootFS.Layers}}')
OBS_LAYERS=$(docker image inspect df-observe:1.0 --format '{{len .RootFS.Layers}}')

if [ "$OBS_LAYERS" -lt $((BASE_LAYERS + 2)) ]; then
  echo "FAIL: Expected at least 2 new layers over alpine:3.18.5 ($BASE_LAYERS), got $OBS_LAYERS."
  exit 1
fi

FILE="$HOME/df-labs/observe_layers.txt"
if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACT=$(tr -d '\r\n' < "$FILE" | xargs)
if [ "$ACT" != "$OBS_LAYERS" ]; then
  echo "FAIL: Expected observe_layers.txt to contain '$OBS_LAYERS', got '$ACT'."
  exit 1
fi

echo "PASS: Two new RUN layers created and observed."
exit 0

