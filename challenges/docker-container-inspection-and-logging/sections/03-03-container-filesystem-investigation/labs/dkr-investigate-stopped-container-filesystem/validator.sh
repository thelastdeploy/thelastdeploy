#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 03-container-filesystem-investigation / dkr-investigate-stopped-container-filesystem
set -euo pipefail

FILE="$HOME/insp-labs/crash.log"

if [ ! -f "$FILE" ] || [ "$(tr -d '\r\n' < "$FILE" | xargs)" != "crash-clue-42" ]; then
  echo "FAIL: Expected $FILE to contain 'crash-clue-42'."
  exit 1
fi

STATUS=$(docker inspect insp-stopped-fs --format '{{.State.Status}}')
if [ "$STATUS" != "exited" ]; then
  echo "FAIL: Container 'insp-stopped-fs' should remain exited, got '$STATUS'."
  exit 1
fi

echo "PASS: Extracted file from stopped container filesystem."
exit 0

