#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-audit-swarm-node-certificates"

student_exec --step-name "Audit Swarm CA expiry and node certificate presence" \
  --cmd 'EXP=$(docker info --format "{{.Swarm.Cluster.Spec.CAConfig.NodeCertExpiry}}")
PRESENT="no"; [ -f /var/lib/docker/swarm/certificates/swarm-node.crt ] && PRESENT="yes"
printf "NODE_CERT_EXPIRY=%s\nCERT_PRESENT=%s\n" "$EXP" "$PRESENT" > "$HOME/swops-labs/cert-audit/audit.txt"
cat "$HOME/swops-labs/cert-audit/audit.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "NODE_CERT_EXPIRY="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm node certificates audited."

