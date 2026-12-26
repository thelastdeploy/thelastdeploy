#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-test-cross-node-service-discovery"

student_exec --step-name "Run probe container and verify overlay DNS VIP resolution" \
  --cmd 'docker run -d --name on-probe --network on-dns-net alpine:3.19 sleep 3600 && VIP=$(docker service inspect -f "{{range .Endpoint.VirtualIPs}}{{.Addr}}{{end}}" on-api | cut -d/ -f1) && RESOLVED=$(docker exec on-probe getent hosts on-api | awk "{print \$1}") && NODES=$(docker node ls -q | wc -l | tr -d " ") && MULTI="false"; [ "$NODES" -ge 2 ] && MULTI="true"; printf "SERVICE_VIP=%s\nRESOLVED_IP=%s\nMULTI_NODE=%s\n" "$VIP" "$RESOLVED" "$MULTI" > "$HOME/on-labs/cross-dns/discovery.txt" && cat "$HOME/on-labs/cross-dns/discovery.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SERVICE_VIP="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay service discovery and node topology verified."

