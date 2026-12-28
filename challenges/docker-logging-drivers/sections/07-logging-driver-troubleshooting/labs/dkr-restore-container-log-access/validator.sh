#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-restore-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-restore-app' is not running."
  exit 1
fi

DRV=$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-restore-app)
if [ "$DRV" != "local" ]; then
  echo "FAIL: Expected LogConfig.Type=local on log-restore-app, got '$DRV'."
  exit 1
fi

if ! docker logs log-restore-app 2>&1 | grep -q "restored-access-ok"; then
  echo "FAIL: Expected 'restored-access-ok' in docker logs log-restore-app."
  exit 1
fi

echo "PASS: Container log access restored with local driver."

