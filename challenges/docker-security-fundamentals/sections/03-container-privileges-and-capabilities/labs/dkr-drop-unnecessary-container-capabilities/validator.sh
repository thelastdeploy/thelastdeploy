#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-no-caps 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-no-caps' is not running."
  exit 1
fi

CAP_DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' sec-no-caps)
if [[ "$CAP_DROP" != *"ALL"* ]]; then
  echo "FAIL: 'sec-no-caps' must be started with --cap-drop=ALL."
  exit 1
fi

CAP_EFF=$(docker exec sec-no-caps awk '/^CapEff:/{print $2}' /proc/self/status | tr -d '\r\n')
if [ "$CAP_EFF" != "0000000000000000" ]; then
  echo "FAIL: Expected CapEff=0000000000000000, got '$CAP_EFF'."
  exit 1
fi

echo "PASS: Container 'sec-no-caps' running with zero effective capabilities."

