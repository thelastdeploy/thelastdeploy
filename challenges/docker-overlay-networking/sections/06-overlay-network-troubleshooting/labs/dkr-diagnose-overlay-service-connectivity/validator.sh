#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/diag-svc/fix.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

NET_ID=$(docker network inspect -f '{{.Id}}' on-net-a)
docker service inspect -f '{{json .Spec.TaskTemplate.Networks}}' on-api-broken | grep -q "$NET_ID" || {
  echo "FAIL: on-api-broken is not attached to on-net-a."
  exit 1
}

grep -q "^SHARED_NETWORK=on-net-a$" "$OUT" || { echo "FAIL: SHARED_NETWORK=on-net-a missing"; exit 1; }
grep -q "^SERVICES_CONNECTED=true$" "$OUT" || { echo "FAIL: SERVICES_CONNECTED=true missing"; exit 1; }

echo "PASS: Overlay service connectivity diagnosed and fixed."

