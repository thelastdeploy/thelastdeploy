#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/attachable/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

ATT=$(docker network inspect -f '{{.Attachable}}' on-attach-net 2>/dev/null || true)
IP=$(docker inspect -f '{{with index .NetworkSettings.Networks "on-attach-net"}}{{.IPAddress}}{{end}}' on-standalone-ctr 2>/dev/null || true)
if [[ "$ATT" != "true" || -z "$IP" ]]; then
  echo "FAIL: on-attach-net must be attachable and on-standalone-ctr must be connected."
  exit 1
fi

grep -q "^ATTACHABLE=true$" "$OUT" || { echo "FAIL: ATTACHABLE=true missing"; exit 1; }
grep -q "^CONNECTED_CONTAINER=on-standalone-ctr$" "$OUT" || { echo "FAIL: CONNECTED_CONTAINER=on-standalone-ctr missing"; exit 1; }

echo "PASS: Attachable overlay network and standalone container verified."

