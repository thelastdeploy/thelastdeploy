#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-buf-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-buf-app' is not running."
  exit 1
fi

CFG=$(docker inspect --format '{{json .HostConfig.LogConfig.Config}}' log-buf-app)
if ! echo "$CFG" | jq -e '.mode=="non-blocking" and .["max-buffer-size"]=="4m"' >/dev/null 2>&1; then
  echo "FAIL: Expected mode=non-blocking and max-buffer-size=4m, got: $CFG"
  exit 1
fi

echo "PASS: Non-blocking ring buffer capacity configured to 4m."

