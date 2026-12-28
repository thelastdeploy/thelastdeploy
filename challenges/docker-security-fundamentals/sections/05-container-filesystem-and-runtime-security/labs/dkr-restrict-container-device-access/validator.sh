#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-dev-risky 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-dev-risky' is not running."
  exit 1
fi

DEVS=$(docker inspect --format '{{len .HostConfig.Devices}}' sec-dev-risky)
PRIV=$(docker inspect --format '{{.HostConfig.Privileged}}' sec-dev-risky)
if [ "$DEVS" -ne 0 ] || [ "$PRIV" = "true" ]; then
  echo "FAIL: 'sec-dev-risky' still has host devices ($DEVS) or privileged=$PRIV."
  exit 1
fi

echo "PASS: Host device access removed from 'sec-dev-risky'."

