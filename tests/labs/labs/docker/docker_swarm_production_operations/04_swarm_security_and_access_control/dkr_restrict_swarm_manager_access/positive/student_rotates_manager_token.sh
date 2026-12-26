#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-restrict-swarm-manager-access"

student_exec --step-name "Rotate Swarm manager join token" \
  --cmd 'OLD=$(docker swarm join-token -q manager) && NEW=$(docker swarm join-token --rotate -q manager) && printf "OLD_TOKEN=%s\nNEW_TOKEN=%s\n" "$OLD" "$NEW" > "$HOME/swops-labs/restrict-mgr/tokens.txt" && grep -q "NEW_TOKEN=" "$HOME/swops-labs/restrict-mgr/tokens.txt"' \
  --expect-exit-code 0

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager join token rotated."

