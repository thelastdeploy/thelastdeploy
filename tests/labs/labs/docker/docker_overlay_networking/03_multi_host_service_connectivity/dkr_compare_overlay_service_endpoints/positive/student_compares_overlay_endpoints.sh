#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-overlay-service-endpoints"

student_exec --step-name "Create vip and dnsrr Swarm services and compare endpoints" \
  --cmd 'docker service create --detach=true --name on-vip-svc --network on-ep-net alpine:3.19 sleep 3600 && docker service create --detach=true --name on-dnsrr-svc --endpoint-mode dnsrr --network on-ep-net alpine:3.19 sleep 3600 && V_CNT=$(docker service inspect -f "{{len .Endpoint.VirtualIPs}}" on-vip-svc) && D_CNT=$(docker service inspect -f "{{len .Endpoint.VirtualIPs}}" on-dnsrr-svc) && printf "VIP_MODE=vip\nVIP_COUNT=%s\nDNSRR_MODE=dnsrr\nDNSRR_VIP_COUNT=%s\n" "$V_CNT" "$D_CNT" > "$HOME/on-labs/endpoint-modes/modes.txt" && cat "$HOME/on-labs/endpoint-modes/modes.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DNSRR_VIP_COUNT=0"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay service endpoint modes compared."

