#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-uid-gid 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-uid-gid' is not running."
  exit 1
fi

UID_VAL=$(docker exec hrd-uid-gid id -u | tr -d '\r\n')
GID_VAL=$(docker exec hrd-uid-gid id -g | tr -d '\r\n')
if [ "$UID_VAL" != "10001" ] || [ "$GID_VAL" != "20002" ]; then
  echo "FAIL: Expected UID 10001 and GID 20002, got $UID_VAL:$GID_VAL."
  exit 1
fi

echo "PASS: Container 'hrd-uid-gid' running as 10001:20002."

