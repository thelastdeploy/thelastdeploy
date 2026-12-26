#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-create-attachable-overlay-network"

student_exec --step-name "Create attachable overlay network and connect standalone container" \
  --cmd 'docker network create --driver overlay --attachable on-attach-net && docker run -d --name on-standalone-ctr --network on-attach-net alpine:3.19 sleep 3600 && printf "ATTACHABLE=true\nCONNECTED_CONTAINER=on-standalone-ctr\n" > "$HOME/on-labs/attachable/status.txt" && cat "$HOME/on-labs/attachable/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ATTACHABLE=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Attachable overlay network and standalone container verified."

