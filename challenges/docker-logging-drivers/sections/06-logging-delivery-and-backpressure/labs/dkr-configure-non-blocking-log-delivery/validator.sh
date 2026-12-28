#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-nonblock-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-nonblock-app' is not running."
  exit 1
fi

MODE=$(docker inspect --format '{{index .HostConfig.LogConfig.Config "mode"}}' log-nonblock-app)
if [ "$MODE" != "non-blocking" ]; then
  echo "FAIL: Expected log-opt mode=non-blocking, got '$MODE'."
  exit 1
fi

echo "PASS: Non-blocking log delivery configured on 'log-nonblock-app'."

