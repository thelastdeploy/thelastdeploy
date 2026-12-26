#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-swarm-node-membership"

student_exec --step-name "Inspect Swarm node membership fields" \
  --cmd 'NID=$(docker node inspect self -f "{{.ID}}")
HOST=$(docker node inspect self -f "{{.Description.Hostname}}")
ROLE=$(docker node inspect self -f "{{.Spec.Role}}")
AVAIL=$(docker node inspect self -f "{{.Spec.Availability}}")
cat << EOF > "$HOME/sw-labs/membership/node.txt"
NODE_ID=$NID
HOSTNAME=$HOST
ROLE=$ROLE
AVAILABILITY=$AVAIL
EOF
cat "$HOME/sw-labs/membership/node.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ROLE=manager"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm node membership inspected."

