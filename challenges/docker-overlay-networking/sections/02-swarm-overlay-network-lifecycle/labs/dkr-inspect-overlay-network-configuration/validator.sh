#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/inspect-overlay/config.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

DRV=$(docker network inspect -f '{{.Driver}}' on-inspect-net 2>/dev/null || true)
SCOPE=$(docker network inspect -f '{{.Scope}}' on-inspect-net 2>/dev/null || true)
ATT=$(docker network inspect -f '{{.Attachable}}' on-inspect-net 2>/dev/null || true)
SUB=$(docker network inspect -f '{{range .IPAM.Config}}{{.Subnet}}{{end}}' on-inspect-net 2>/dev/null || true)

grep -q "^DRIVER=$DRV$" "$OUT" || { echo "FAIL: DRIVER mismatch (expected $DRV)"; exit 1; }
grep -q "^SCOPE=$SCOPE$" "$OUT" || { echo "FAIL: SCOPE mismatch (expected $SCOPE)"; exit 1; }
grep -q "^ATTACHABLE=$ATT$" "$OUT" || { echo "FAIL: ATTACHABLE mismatch (expected $ATT)"; exit 1; }
grep -q "^SUBNET=$SUB$" "$OUT" || { echo "FAIL: SUBNET mismatch (expected $SUB)"; exit 1; }

echo "PASS: Overlay network configuration inspected."

