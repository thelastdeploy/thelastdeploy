#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-connect-services-across-overlay-network"

student_exec --step-name "Create Swarm services on overlay network and record node topology" \
  --cmd 'docker service create --detach=true --name on-backend --network on-svc-net alpine:3.19 sleep 3600 && docker service create --detach=true --name on-client --network on-svc-net alpine:3.19 sleep 3600 && NODES=$(docker node ls -q | wc -l | tr -d " ") && CAP="no"; [ "$NODES" -ge 2 ] && CAP="yes"; printf "NETWORK=on-svc-net\nSWARM_NODES=%s\nCROSS_HOST_CAPABLE=%s\n" "$NODES" "$CAP" > "$HOME/on-labs/connect-svc/status.txt" && cat "$HOME/on-labs/connect-svc/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "NETWORK=on-svc-net"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay services connected and node topology recorded."

