#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 05-docker-exec-and-command-interaction / dkr-execute-commands-in-running-containers
set -euo pipefail

if ! docker inspect cli-exec-target >/dev/null 2>&1; then
  echo "FAIL: Container 'cli-exec-target' does not exist."
  exit 1
fi

CONTENT=$(docker exec cli-exec-target cat /tmp/status.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$CONTENT" != "exec-verified" ]; then
  echo "FAIL: Expected '/tmp/status.txt' inside 'cli-exec-target' to contain 'exec-verified', got '${CONTENT:-<missing>}'."
  exit 1
fi

echo "PASS: Command executed inside running container."
exit 0

