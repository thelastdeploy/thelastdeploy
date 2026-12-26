#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-diagnose-overlay-mtu-mismatch"

student_exec --step-name "Recreate overlay network with 1400 MTU and reattach container" \
  --cmd 'docker rm -f on-mtu-ctr && docker network rm on-mtu-net && for i in $(seq 1 10); do docker network inspect on-mtu-net >/dev/null 2>&1 || break; sleep 1; done && docker network create --driver overlay --attachable --opt com.docker.network.driver.mtu=1400 on-mtu-net && docker run -d --name on-mtu-ctr --network on-mtu-net alpine:3.19 sleep 3600 && MTU=$(docker exec on-mtu-ctr cat /sys/class/net/eth0/mtu) && echo "MTU=$MTU" > "$HOME/on-labs/mtu-fix/mtu.txt" && cat "$HOME/on-labs/mtu-fix/mtu.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "MTU=1350"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay MTU mismatch diagnosed and fixed."

