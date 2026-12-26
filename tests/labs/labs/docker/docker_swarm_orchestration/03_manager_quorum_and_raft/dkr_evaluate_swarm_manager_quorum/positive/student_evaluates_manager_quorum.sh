#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-evaluate-swarm-manager-quorum"

student_exec --step-name "Compute Raft quorum and fault tolerance" \
  --cmd 'N=$(docker info --format "{{.Swarm.Managers}}")
Q=$(( N / 2 + 1 ))
FT=$(( (N - 1) / 2 ))
cat << EOF > "$HOME/sw-labs/quorum/quorum.txt"
LIVE_MANAGERS=$N
LIVE_QUORUM=$Q
LIVE_FAULT_TOLERANCE=$FT
THREE_MGR_FAULT_TOLERANCE=1
FIVE_MGR_FAULT_TOLERANCE=2
EOF
cat "$HOME/sw-labs/quorum/quorum.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "FIVE_MGR_FAULT_TOLERANCE=2"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager quorum evaluated."

