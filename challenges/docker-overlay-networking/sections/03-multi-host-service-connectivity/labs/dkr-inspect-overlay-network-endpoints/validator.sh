#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/net-endpoints/endpoints.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

PEERS=$(docker network inspect -f '{{len .Peers}}' on-ep-inspect-net)
IP4=$(docker inspect -f '{{with index .NetworkSettings.Networks "on-ep-inspect-net"}}{{.IPAddress}}/{{.IPPrefixLen}}{{end}}' on-ep-ctr)

grep -q "^CONTAINER_NAME=on-ep-ctr$" "$OUT" || { echo "FAIL: CONTAINER_NAME=on-ep-ctr missing"; exit 1; }
grep -q "^IPV4_ADDRESS=$IP4$" "$OUT" || { echo "FAIL: IPV4_ADDRESS mismatch (expected $IP4)"; exit 1; }
grep -q "^PEER_COUNT=$PEERS$" "$OUT" || { echo "FAIL: PEER_COUNT mismatch (expected $PEERS)"; exit 1; }

echo "PASS: Overlay network endpoints inspected."

