#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-json-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-json-app' is not running."
  exit 1
fi

DRV=$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-json-app)
if [ "$DRV" != "json-file" ]; then
  echo "FAIL: Expected LogConfig.Type=json-file, got '$DRV'."
  exit 1
fi

if ! docker logs log-json-app 2>&1 | grep -q "json-log-line"; then
  echo "FAIL: Expected 'json-log-line' in docker logs log-json-app."
  exit 1
fi

echo "PASS: Container 'log-json-app' configured with json-file logging driver."

