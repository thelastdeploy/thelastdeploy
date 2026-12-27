#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-verify-swarm-cluster-after-upgrade"

student_exec --step-name "Verify Swarm node status, reachability, and service convergence" \
  --cmd 'ST=$(docker node inspect self -f "{{.Status.State}}")
AV=$(docker node inspect self -f "{{.Spec.Availability}}")
RC=$(docker node inspect self -f "{{.ManagerStatus.Reachability}}")
RP=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"swops-verify-svc\"{print \$2}")
cat << EOF > "$HOME/swops-labs/post-upgrade/verify.txt"
NODE_STATE=$ST
NODE_AVAILABILITY=$AV
MANAGER_REACHABILITY=$RC
SERVICE_REPLICAS=$RP
EOF
cat "$HOME/swops-labs/post-upgrade/verify.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SERVICE_REPLICAS=2/2"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Post-upgrade Swarm cluster health verified."

