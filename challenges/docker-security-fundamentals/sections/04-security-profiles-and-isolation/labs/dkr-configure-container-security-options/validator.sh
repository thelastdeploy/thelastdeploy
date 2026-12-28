#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-opts-hardened 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-opts-hardened' is not running."
  exit 1
fi

NNP=$(docker exec sec-opts-hardened awk '/^NoNewPrivs:/{print $2}' /proc/self/status | tr -d '\r\n')
if [ "$NNP" != "1" ]; then
  echo "FAIL: Expected NoNewPrivs=1 inside 'sec-opts-hardened', got '$NNP'."
  exit 1
fi

DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' sec-opts-hardened)
if [[ "$DROP" != *"ALL"* ]]; then
  echo "FAIL: 'sec-opts-hardened' must also have --cap-drop=ALL."
  exit 1
fi

echo "PASS: Container hardened with no-new-privileges:true and --cap-drop=ALL."

