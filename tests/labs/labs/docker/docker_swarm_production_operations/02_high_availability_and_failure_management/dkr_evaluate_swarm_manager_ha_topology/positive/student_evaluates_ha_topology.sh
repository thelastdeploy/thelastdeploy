#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-evaluate-swarm-manager-ha-topology"

student_exec --step-name "Evaluate Swarm manager HA topology" \
  --cmd 'MGRS=$(docker info --format "{{.Swarm.Managers}}")
NODES=$(docker info --format "{{.Swarm.Nodes}}")
HA="false"
if [ "$MGRS" -ge 3 ] && [ $((MGRS % 2)) -eq 1 ]; then
  HA="true"
fi
cat << EOF > "$HOME/swops-labs/ha-topo/eval.txt"
LIVE_MANAGERS=$MGRS
LIVE_NODES=$NODES
HA_READY=$HA
RECOMMENDED_PROD_MANAGERS=3
EOF
cat "$HOME/swops-labs/ha-topo/eval.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "RECOMMENDED_PROD_MANAGERS=3"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager HA topology evaluated."

