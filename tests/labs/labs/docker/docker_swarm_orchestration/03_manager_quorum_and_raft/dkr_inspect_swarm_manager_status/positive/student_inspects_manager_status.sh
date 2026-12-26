#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-swarm-manager-status"

student_exec --step-name "Inspect Swarm manager count, leader flag, and reachability" \
  --cmd 'MGRS=$(docker info --format "{{.Swarm.Managers}}")
LEADER=$(docker node inspect self --format "{{.ManagerStatus.Leader}}")
REACH=$(docker node inspect self --format "{{.ManagerStatus.Reachability}}")
cat << EOF > "$HOME/sw-labs/mgr-status/status.txt"
MANAGER_COUNT=$MGRS
IS_LEADER=$LEADER
REACHABILITY=$REACH
EOF
cat "$HOME/sw-labs/mgr-status/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "IS_LEADER="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager status inspected."

