#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-recover-from-overlay-network-failures"

student_exec --step-name "Recreate overlay as attachable and connect standalone container" \
  --cmd 'docker network rm on-rec-net && docker network create --driver overlay --attachable on-rec-net && docker run -d --name on-rec-ctr --network on-rec-net alpine:3.19 sleep 3600 && printf "RECOVERED=true\nATTACHABLE=true\n" > "$HOME/on-labs/recover/status.txt" && cat "$HOME/on-labs/recover/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "RECOVERED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Recovered from non-attachable overlay network failure."

