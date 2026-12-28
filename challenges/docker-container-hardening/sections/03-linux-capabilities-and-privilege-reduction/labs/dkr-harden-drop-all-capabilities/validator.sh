#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-cap-zero 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-cap-zero' is not running."
  exit 1
fi

DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' hrd-cap-zero)
SECOPT=$(docker inspect --format '{{.HostConfig.SecurityOpt}}' hrd-cap-zero)
CAPEFF=$(docker exec hrd-cap-zero awk '/^CapEff:/{print $2}' /proc/self/status | tr -d '\r\n')

if [[ "$DROP" != *"ALL"* ]] || [[ "$SECOPT" != *"no-new-privileges"* ]] || [ "$CAPEFF" != "0000000000000000" ]; then
  echo "FAIL: Expected CapDrop=[ALL], no-new-privileges, and CapEff=0000000000000000."
  exit 1
fi

echo "PASS: Container 'hrd-cap-zero' running with all capabilities dropped."

