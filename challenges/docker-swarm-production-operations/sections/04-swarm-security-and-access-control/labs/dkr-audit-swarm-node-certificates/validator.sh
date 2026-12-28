#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/cert-audit/audit.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXP=$(docker info --format '{{.Swarm.Cluster.Spec.CAConfig.NodeCertExpiry}}')
PRESENT="no"
[[ -f /var/lib/docker/swarm/certificates/swarm-node.crt ]] && PRESENT="yes"

grep -q "^NODE_CERT_EXPIRY=$EXP$" "$OUT" || { echo "FAIL: NODE_CERT_EXPIRY mismatch (expected $EXP)"; exit 1; }
grep -q "^CERT_PRESENT=$PRESENT$" "$OUT" || { echo "FAIL: CERT_PRESENT mismatch (expected $PRESENT)"; exit 1; }

echo "PASS: Swarm node certificates audited."

