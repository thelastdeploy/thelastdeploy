#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-handle-swarm-manager-failure"

student_exec --step-name "Analyze incident log and write Raft quorum recovery plan" \
  --cmd 'grep -q "does not have a leader" "$HOME/swops-labs/mgr-failure/incident.log" && cat << "EOF" > "$HOME/swops-labs/mgr-failure/recovery-plan.txt"
QUORUM_REQUIRED=2
SURVIVING_MANAGERS=1
QUORUM_LOST=true
RECOVERY_COMMAND=docker swarm init --force-new-cluster
EOF
cat "$HOME/swops-labs/mgr-failure/recovery-plan.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "QUORUM_LOST=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager failure recovery plan verified."

