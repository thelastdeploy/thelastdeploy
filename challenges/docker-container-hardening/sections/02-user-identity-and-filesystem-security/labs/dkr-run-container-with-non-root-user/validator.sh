#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-nonroot 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-nonroot' is not running."
  exit 1
fi

UID_VAL=$(docker exec hrd-nonroot id -u | tr -d '\r\n')
if [ "$UID_VAL" != "10001" ]; then
  echo "FAIL: Expected UID 10001 inside hrd-nonroot, got '$UID_VAL'."
  exit 1
fi

echo "PASS: Container 'hrd-nonroot' running as UID 10001."

