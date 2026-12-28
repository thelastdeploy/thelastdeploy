#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-offline-worker 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-offline-worker' is not running."
  exit 1
fi

NET=$(docker inspect --format '{{.HostConfig.NetworkMode}}' hrd-offline-worker)
if [ "$NET" != "none" ]; then
  echo "FAIL: Expected NetworkMode=none, got '$NET'."
  exit 1
fi

echo "PASS: Offline worker running with --network=none."

