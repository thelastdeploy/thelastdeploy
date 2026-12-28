#!/bin/bash
# validator.sh — docker-engine-architecture / 06-docker-engine-component-interactions / dkr-investigate-image-pull-workflow
set -euo pipefail

FILE="$HOME/docker-arch/pull_workflow.txt"

if ! docker image inspect busybox:1.36 >/dev/null 2>&1; then
  echo "FAIL: Image 'busybox:1.36' is not present locally."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_ID=$(docker image inspect busybox:1.36 --format '{{.Id}}')
EXPECTED_LAYERS=$(docker image inspect busybox:1.36 --format '{{len .RootFS.Layers}}')

ACTUAL_ID=$(grep -E '^image_id=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_LAYERS=$(grep -E '^layer_count=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_ID" != "$EXPECTED_ID" ]; then
  echo "FAIL: Expected image_id='$EXPECTED_ID', got '${ACTUAL_ID:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_LAYERS" != "$EXPECTED_LAYERS" ]; then
  echo "FAIL: Expected layer_count='$EXPECTED_LAYERS', got '${ACTUAL_LAYERS:-<missing>}'."
  exit 1
fi

echo "PASS: busybox:1.36 pull workflow and image metadata verified."
exit 0

