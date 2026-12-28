#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-missing-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-missing-app' is not running."
  exit 1
fi

if ! docker logs log-missing-app 2>&1 | grep -q "app-log-restored"; then
  echo "FAIL: Expected 'app-log-restored' in docker logs log-missing-app."
  exit 1
fi

echo "PASS: Container logs restored to stdout and visible via docker logs."

