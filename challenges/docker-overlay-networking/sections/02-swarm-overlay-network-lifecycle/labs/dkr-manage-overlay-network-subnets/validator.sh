#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/subnets/ipam.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

SUB=$(docker network inspect -f '{{range .IPAM.Config}}{{.Subnet}}{{end}}' on-subnet-net 2>/dev/null || true)
GW=$(docker network inspect -f '{{range .IPAM.Config}}{{.Gateway}}{{end}}' on-subnet-net 2>/dev/null || true)
if [[ "$SUB" != "10.77.0.0/24" || "$GW" != "10.77.0.1" ]]; then
  echo "FAIL: on-subnet-net IPAM mismatch (got $SUB / $GW)."
  exit 1
fi

grep -q "^SUBNET=10.77.0.0/24$" "$OUT" || { echo "FAIL: SUBNET=10.77.0.0/24 missing"; exit 1; }
grep -q "^GATEWAY=10.77.0.1$" "$OUT" || { echo "FAIL: GATEWAY=10.77.0.1 missing"; exit 1; }

echo "PASS: Overlay network subnet and gateway verified."

