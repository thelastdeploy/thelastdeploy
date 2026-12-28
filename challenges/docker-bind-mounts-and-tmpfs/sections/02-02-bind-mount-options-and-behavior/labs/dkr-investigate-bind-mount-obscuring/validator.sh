#!/bin/bash
# validator.sh — docker-bind-mounts-and-tmpfs / 02-bind-mount-options-and-behavior / dkr-investigate-bind-mount-obscuring
set -euo pipefail

FILE="$HOME/bm-labs/obscure_result.txt"

if ! docker inspect bm-obscure-app >/dev/null 2>&1 || [ "$(docker inspect bm-obscure-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'bm-obscure-app' must exist and be running."
  exit 1
fi

if ! docker exec bm-obscure-app test -f /opt/app/host.txt; then
  echo "FAIL: /opt/app/host.txt is not visible inside 'bm-obscure-app'."
  exit 1
fi

if docker exec bm-obscure-app test -e /opt/app/orig.txt; then
  echo "FAIL: /opt/app/orig.txt should be obscured by the bind mount."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ORIG_V=$(grep -E '^orig_visible=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
HOST_V=$(grep -E '^host_visible=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ORIG_V" != "no" ] || [ "$HOST_V" != "yes" ]; then
  echo "FAIL: Expected orig_visible=no and host_visible=yes in $FILE."
  exit 1
fi

echo "PASS: Bind mount obscuring behavior observed and recorded."
exit 0

