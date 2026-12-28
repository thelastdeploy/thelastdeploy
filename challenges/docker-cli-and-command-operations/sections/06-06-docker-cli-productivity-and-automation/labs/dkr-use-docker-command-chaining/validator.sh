#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 06-docker-cli-productivity-and-automation / dkr-use-docker-command-chaining
set -euo pipefail

for c in cli-chain-1 cli-chain-2 cli-chain-3; do
  if docker inspect "$c" >/dev/null 2>&1; then
    echo "FAIL: Exited container '$c' still exists."
    exit 1
  fi
done

if ! docker inspect cli-chain-keep >/dev/null 2>&1; then
  echo "FAIL: Running container 'cli-chain-keep' was removed."
  exit 1
fi

if [ "$(docker inspect cli-chain-keep --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'cli-chain-keep' is not running."
  exit 1
fi

echo "PASS: Exited containers removed via command chaining while running container preserved."
exit 0

