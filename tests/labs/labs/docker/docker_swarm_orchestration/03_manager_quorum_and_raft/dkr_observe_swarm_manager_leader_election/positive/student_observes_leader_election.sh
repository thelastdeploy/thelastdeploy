#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-observe-swarm-manager-leader-election"

student_exec --step-name "Inspect Swarm leader hostname and Raft election settings" \
  --cmd 'docker info --format "{{json .Swarm.Cluster.Spec.Raft}}" >/dev/null
MGRS=$(docker info --format "{{.Swarm.Managers}}")
HOST=$(docker node inspect self --format "{{.Description.Hostname}}")
POSSIBLE="no"; [ "$MGRS" -ge 2 ] && POSSIBLE="yes"
cat << EOF > "$HOME/sw-labs/leader/election.txt"
LEADER_HOSTNAME=$HOST
MANAGER_COUNT=$MGRS
MULTI_MANAGER_ELECTION_POSSIBLE=$POSSIBLE
EOF
cat "$HOME/sw-labs/leader/election.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "LEADER_HOSTNAME="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager leader state observed."

