#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-local-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-local-app' is not running."
  exit 1
fi

DRV=$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-local-app)
if [ "$DRV" != "local" ]; then
  echo "FAIL: Expected LogConfig.Type=local, got '$DRV'."
  exit 1
fi

if ! docker logs log-local-app 2>&1 | grep -q "local-driver-ok"; then
  echo "FAIL: Expected 'local-driver-ok' in docker logs log-local-app."
  exit 1
fi

echo "PASS: Container 'log-local-app' running with local logging driver."

