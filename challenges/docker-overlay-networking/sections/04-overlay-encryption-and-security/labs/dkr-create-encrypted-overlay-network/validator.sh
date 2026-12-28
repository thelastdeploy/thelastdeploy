#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/enc-create/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

OPTS=$(docker network inspect -f '{{json .Options}}' on-secure-net 2>/dev/null || true)
echo "$OPTS" | grep -q '"encrypted"' || { echo "FAIL: on-secure-net does not have encrypted option set (got $OPTS)."; exit 1; }

grep -q "^NETWORK=on-secure-net$" "$OUT" || { echo "FAIL: NETWORK=on-secure-net missing"; exit 1; }
grep -q "^ENCRYPTED=true$" "$OUT" || { echo "FAIL: ENCRYPTED=true missing"; exit 1; }

echo "PASS: Encrypted overlay network created."

