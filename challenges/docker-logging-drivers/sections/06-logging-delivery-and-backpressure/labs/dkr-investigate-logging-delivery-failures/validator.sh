#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-fail-demo 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-fail-demo' is not running."
  exit 1
fi

CFG=$(docker inspect --format '{{json .HostConfig.LogConfig.Config}}' log-fail-demo)
if ! echo "$CFG" | jq -e '.mode=="non-blocking" and .["max-buffer-size"]=="2m"' >/dev/null 2>&1; then
  echo "FAIL: Expected mode=non-blocking and max-buffer-size=2m on log-fail-demo, got: $CFG"
  exit 1
fi

echo "PASS: Container 'log-fail-demo' updated to non-blocking delivery with 2m buffer."

