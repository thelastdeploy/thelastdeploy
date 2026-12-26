#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-initialize-swarm-cluster"

student_exec --step-name "Initialize Swarm cluster and verify active manager state" \
  --cmd 'docker swarm init --advertise-addr 127.0.0.1 && STATE=$(docker info --format "{{.Swarm.LocalNodeState}}") && CTRL=$(docker info --format "{{.Swarm.ControlAvailable}}") && printf "STATE=%s\nCONTROL=%s\n" "$STATE" "$CTRL" > "$HOME/sw-labs/init/swarm.txt" && cat "$HOME/sw-labs/init/swarm.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "STATE=active"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm cluster initialized."

