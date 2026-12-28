#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-net-bind 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-net-bind' is not running."
  exit 1
fi

DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' sec-net-bind)
ADD=$(docker inspect --format '{{.HostConfig.CapAdd}}' sec-net-bind)

if [[ "$DROP" != *"ALL"* ]] || [[ "$ADD" != *"NET_BIND_SERVICE"* ]]; then
  echo "FAIL: Expected CapDrop=[ALL] and CapAdd=[NET_BIND_SERVICE], got CapDrop=$DROP CapAdd=$ADD."
  exit 1
fi

echo "PASS: Container 'sec-net-bind' running with least-privilege NET_BIND_SERVICE capability."

