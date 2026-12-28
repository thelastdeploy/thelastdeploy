#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-dev-risk 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-dev-risk' is not running."
  exit 1
fi

DEVS=$(docker inspect --format '{{len .HostConfig.Devices}}' hrd-dev-risk)
if [ "$DEVS" -ne 0 ]; then
  echo "FAIL: 'hrd-dev-risk' still has $DEVS device mapping(s)."
  exit 1
fi

echo "PASS: Device mappings removed from 'hrd-dev-risk'."

