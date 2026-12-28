#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/cross-dns/discovery.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

VIP=$(docker service inspect -f '{{range .Endpoint.VirtualIPs}}{{.Addr}}{{end}}' on-api | cut -d/ -f1)
NODES=$(docker node ls -q | wc -l | tr -d ' ')
MULTI="false"
[[ "$NODES" -ge 2 ]] && MULTI="true"

grep -q "^SERVICE_VIP=$VIP$" "$OUT" || { echo "FAIL: SERVICE_VIP mismatch (expected $VIP)"; exit 1; }
grep -q "^RESOLVED_IP=$VIP$" "$OUT" || { echo "FAIL: RESOLVED_IP mismatch (expected $VIP)"; exit 1; }
grep -q "^MULTI_NODE=$MULTI$" "$OUT" || { echo "FAIL: MULTI_NODE mismatch (expected $MULTI)"; exit 1; }

echo "PASS: Overlay service discovery and node topology verified."

