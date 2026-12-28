#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-cap-net 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-cap-net' is not running."
  exit 1
fi

DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' hrd-cap-net)
ADD=$(docker inspect --format '{{.HostConfig.CapAdd}}' hrd-cap-net)
if [[ "$DROP" != *"ALL"* ]] || [[ "$ADD" != *"NET_BIND_SERVICE"* ]]; then
  echo "FAIL: Expected CapDrop=[ALL] and CapAdd=[NET_BIND_SERVICE], got $DROP / $ADD."
  exit 1
fi

echo "PASS: Minimal NET_BIND_SERVICE capability granted after dropping all others."

