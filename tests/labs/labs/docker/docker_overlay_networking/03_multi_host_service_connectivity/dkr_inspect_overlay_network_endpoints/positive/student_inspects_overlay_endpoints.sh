#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-overlay-network-endpoints"

student_exec --step-name "Inspect overlay network container IPv4 and peer count" \
  --cmd 'PEERS=$(docker network inspect -f "{{len .Peers}}" on-ep-inspect-net) && IP4=$(docker inspect -f "{{with index .NetworkSettings.Networks \"on-ep-inspect-net\"}}{{.IPAddress}}/{{.IPPrefixLen}}{{end}}" on-ep-ctr) && printf "CONTAINER_NAME=on-ep-ctr\nIPV4_ADDRESS=%s\nPEER_COUNT=%s\n" "$IP4" "$PEERS" > "$HOME/on-labs/net-endpoints/endpoints.txt" && cat "$HOME/on-labs/net-endpoints/endpoints.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CONTAINER_NAME=on-ep-ctr"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network endpoints inspected."

