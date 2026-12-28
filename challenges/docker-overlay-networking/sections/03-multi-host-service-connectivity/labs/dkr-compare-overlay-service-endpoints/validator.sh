#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/endpoint-modes/modes.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

V_MODE=$(docker service inspect -f '{{if .Spec.EndpointSpec}}{{.Spec.EndpointSpec.Mode}}{{end}}' on-vip-svc 2>/dev/null || true)
V_CNT=$(docker service inspect -f '{{len .Endpoint.VirtualIPs}}' on-vip-svc 2>/dev/null || echo 0)
D_MODE=$(docker service inspect -f '{{if .Spec.EndpointSpec}}{{.Spec.EndpointSpec.Mode}}{{end}}' on-dnsrr-svc 2>/dev/null || true)
D_CNT=$(docker service inspect -f '{{len .Endpoint.VirtualIPs}}' on-dnsrr-svc 2>/dev/null || echo 0)

if [[ "$V_MODE" != "vip" || "$D_MODE" != "dnsrr" ]]; then
  echo "FAIL: Expected vip and dnsrr services (got $V_MODE / $D_MODE)."
  exit 1
fi

grep -q "^VIP_MODE=vip$" "$OUT" || { echo "FAIL: VIP_MODE=vip missing"; exit 1; }
grep -q "^VIP_COUNT=$V_CNT$" "$OUT" || { echo "FAIL: VIP_COUNT mismatch (expected $V_CNT)"; exit 1; }
grep -q "^DNSRR_MODE=dnsrr$" "$OUT" || { echo "FAIL: DNSRR_MODE=dnsrr missing"; exit 1; }
grep -q "^DNSRR_VIP_COUNT=$D_CNT$" "$OUT" || { echo "FAIL: DNSRR_VIP_COUNT mismatch (expected $D_CNT)"; exit 1; }

echo "PASS: Overlay service endpoint modes compared."

