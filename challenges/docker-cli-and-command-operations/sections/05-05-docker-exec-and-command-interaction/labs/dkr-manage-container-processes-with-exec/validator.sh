#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 05-docker-exec-and-command-interaction / dkr-manage-container-processes-with-exec
set -euo pipefail

FILE="$HOME/docker-cli/pid1.txt"

if ! docker inspect cli-proc-box >/dev/null 2>&1; then
  echo "FAIL: Container 'cli-proc-box' does not exist."
  exit 1
fi

if [ "$(docker inspect cli-proc-box --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'cli-proc-box' is not running."
  exit 1
fi

if docker exec cli-proc-box ps -ef | grep -v grep | grep -q 'sleep 500'; then
  echo "FAIL: Background process 'sleep 500' is still running inside 'cli-proc-box'."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACTUAL=$(tr -d '\r\n' < "$FILE" | xargs)
if [[ "$ACTUAL" != *"sleep 1000"* ]] && [[ "$ACTUAL" != *"sleep"* ]]; then
  echo "FAIL: Expected pid1.txt to contain 'sleep 1000', got '$ACTUAL'."
  exit 1
fi

echo "PASS: Container processes inspected and managed via docker exec."
exit 0

