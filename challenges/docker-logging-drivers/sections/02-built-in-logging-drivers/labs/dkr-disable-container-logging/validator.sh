#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-disabled-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-disabled-app' is not running."
  exit 1
fi

DRV=$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-disabled-app)
if [ "$DRV" != "none" ]; then
  echo "FAIL: Expected LogConfig.Type=none, got '$DRV'."
  exit 1
fi

if docker logs log-disabled-app >/dev/null 2>&1; then
  echo "FAIL: Expected docker logs log-disabled-app to fail when logging is disabled."
  exit 1
fi

echo "PASS: Container 'log-disabled-app' running with --log-driver=none."

