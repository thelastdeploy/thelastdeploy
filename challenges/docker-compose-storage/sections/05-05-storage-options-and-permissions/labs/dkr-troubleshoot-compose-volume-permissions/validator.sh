#!/bin/bash
# validator.sh — docker-compose-storage / 05-storage-options-and-permissions / dkr-troubleshoot-compose-volume-permissions
set -euo pipefail

CID=$(docker compose -p cs-perm ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' in 'cs-perm' is not running."
  exit 1
fi

VAL=$(docker compose -p cs-perm exec -T app cat /data/ok.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$VAL" != "perm-fixed" ]; then
  echo "FAIL: Expected /data/ok.txt to contain 'perm-fixed', got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Compose volume permissions fixed for UID 1000."
exit 0

