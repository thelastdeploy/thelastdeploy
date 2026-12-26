#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-debug-overlay-network-traffic"

student_exec --step-name "Verify ping connectivity and target IP on overlay network" \
  --cmd 'docker exec on-dbg-a ping -c 2 on-dbg-b && TARGET_IP=$(docker inspect -f "{{with index .NetworkSettings.Networks \"on-dbg-net\"}}{{.IPAddress}}{{end}}" on-dbg-b) && printf "PING_SUCCESS=true\nTARGET_IP=%s\n" "$TARGET_IP" > "$HOME/on-labs/debug-traffic/traffic.txt" && cat "$HOME/on-labs/debug-traffic/traffic.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "PING_SUCCESS=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay network traffic debugged."

