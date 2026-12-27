#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-audit-swarm-cluster-health"

student_exec --step-name "Audit Swarm cluster state, node state, managers, and service replicas" \
  --cmd 'SW_STATE=$(docker info --format "{{.Swarm.LocalNodeState}}")
N_STATE=$(docker node inspect self -f "{{.Status.State}}")
MGRS=$(docker info --format "{{.Swarm.Managers}}")
SVC_REPS=$(docker service ls --format "{{.Name}} {{.Replicas}}" | awk "\$1==\"swops-health-svc\"{print \$2}")
cat << EOF > "$HOME/swops-labs/health-audit/health.txt"
SWARM_STATE=$SW_STATE
NODE_STATE=$N_STATE
MANAGERS=$MGRS
SWOPS_HEALTH_SVC=$SVC_REPS
EOF
cat "$HOME/swops-labs/health-audit/health.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SWOPS_HEALTH_SVC=1/1"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm cluster health audited."

