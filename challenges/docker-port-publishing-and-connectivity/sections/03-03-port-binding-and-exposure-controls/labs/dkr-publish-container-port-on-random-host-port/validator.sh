#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 03-port-binding-and-exposure-controls / dkr-publish-container-port-on-random-host-port
set -euo pipefail

FILE="$HOME/port-labs/random_port.txt"

if ! docker inspect port-ephemeral-web >/dev/null 2>&1 || [ "$(docker inspect port-ephemeral-web --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'port-ephemeral-web' must exist and be running."
  exit 1
fi

EXP_PORT=$(docker port port-ephemeral-web 80/tcp | head -n1 | awk -F: '{print $NF}' | xargs)
if [ -z "$EXP_PORT" ]; then
  echo "FAIL: Port 80/tcp is not published on 'port-ephemeral-web'."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACT_PORT=$(tr -d '\r\n' < "$FILE" | xargs)
if [ "$ACT_PORT" != "$EXP_PORT" ]; then
  echo "FAIL: Expected random host port '$EXP_PORT', got '$ACT_PORT'."
  exit 1
fi

echo "PASS: Ephemeral host port published and recorded."
exit 0

